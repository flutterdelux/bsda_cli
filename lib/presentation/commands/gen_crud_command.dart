import '../../core/extensions/arg_results_x.dart';
import '../../core/extensions/crud_param_x.dart';
import '../../domain/params/crud_param.dart';
import '../../domain/params/feature_param.dart';
import '../../infrastructure/services/crud_service.dart';
import '../../infrastructure/services/helpers/file_service.dart';
import '../resolvers/crud_resolver.dart';
import 'wrapper/feature_gate_command.dart';

class GenCrudCommand extends FeatureGateCommand {
  final CrudService _crudService;
  final FileService _fileService;

  GenCrudCommand({
    required CrudService crudService,
    required FileService fileService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _crudService = crudService,
       _fileService = fileService {
    argParser
      ..addFlag(
        CrudResolverKeys.crud,
        negatable: false,
        help: 'Generate CRUD implementation based on an existing model.',
      )
      ..addOption(
        CrudResolverKeys.model,
        help: 'Target model name inside the feature (e.g., --model note).',
      );
  }

  @override
  String get name => 'crud';

  @override
  String get description =>
      'Generates CRUD repository, service, and handler methods from an existing model.';

  @override
  String get invocation =>
      'bsda gen --ver <v1> -f <feature> --model <model_name> --crud';

  @override
  bool get featureShouldExists => true;

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final CrudParam crud;
    try {
      crud = CrudResolver.resolve(
        data: argResults?.toMap() ?? {},
        feature: feature,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    if (!await _fileService.exists(crud.modelPath)) {
      logger.error(
        'Model "${crud.modelName}.dart" not found at ${crud.modelPath}.\n'
        'Run "bsda gen --model ${crud.modelName} -f ${crud.featureName} --ver ${crud.versionName} -p ..." first.',
      );
      return errorUsage;
    }

    final progress = logger.progress(
      'Generating CRUD for "${crud.featureName}" using model "${crud.modelName}"...',
    );

    try {
      await _crudService.generate(
        crud: crud,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete(
        'CRUD for "${crud.featureName}" generated successfully!',
      );

      final reportBuffer = reportService.generateReport(
        operationLabel: 'CRUD Generation Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to generate CRUD: $e');
      return errorSystem;
    }
  }
}
