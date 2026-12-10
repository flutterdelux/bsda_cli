import '../../../core/extensions/arg_results_x.dart';
import '../../../core/extensions/model_param_x.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/model_param.dart';
import '../../../infrastructure/services/helpers/file_service.dart';
import '../../../infrastructure/services/model_service.dart';
import '../../resolvers/model_resolver.dart';
import '../wrapper/feature_gate_command.dart';

class GenModelCommand extends FeatureGateCommand {
  final ModelService _modelService;
  final FileService _fileService;

  GenModelCommand({
    required ModelService modelService,
    required FileService fileService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _modelService = modelService,
       _fileService = fileService {
    argParser
      ..addOption(
        ModelResolverKeys.model,
        help: 'Define model name (e.g., --model "note").',
      )
      ..addMultiOption(
        ModelResolverKeys.prop,
        abbr: 'p',
        help:
            'Define model property (e.g., -p "String:id" -p "bool:isPinned:false").',
      )
      ..addOption(
        ModelResolverKeys.table,
        help: 'Database table name for this model (e.g., --table notes).',
      );
  }

  @override
  String get name => 'model';

  @override
  String get description =>
      'Generates a Freezed + JsonSerializable model inside a feature.';

  @override
  String get invocation =>
      'bsda gen --ver <v1> -f <feature> --model <model_name> -p "<type>:<name>[:default]" [--table <table>]';

  @override
  bool get featureShouldExists => true;

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final ModelParam model;
    try {
      model = ModelResolver.resolve(
        data: argResults?.toMap() ?? {},
        feature: feature,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    if (await _fileService.exists(model.modelPath)) {
      logger.error('Model file already exists at ${model.modelPath}');
      return errorUsage;
    }

    final progress = logger.progress(
      'Generating model "${model.modelName}" in feature "${model.featureName}"...',
    );

    try {
      await _modelService.generate(
        model: model,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('Model "${model.modelName}" successfully generated!');

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Model Generation Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to generate model "${model.modelName}": $e');
      return errorSystem;
    }
  }
}
