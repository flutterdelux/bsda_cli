import '../../../core/extensions/arg_results_x.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/model_param.dart';
import '../../../infrastructure/services/model_service.dart';
import '../../resolvers/model_resolver.dart';
import '../wrapper/feature_gate_command.dart';

class RmModelCommand extends FeatureGateCommand {
  final ModelService _modelService;

  RmModelCommand({
    required ModelService modelService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _modelService = modelService {
    argParser.addOption(
      ModelResolverKeys.model,
      help: 'Model name in snake_case (e.g., --model note_create_request).',
    );
  }

  @override
  String get name => 'model';

  @override
  String get description =>
      'Removes a model and its generated Freezed/JSON files from a feature.';

  @override
  String get invocation =>
      'bsda rm --model <model_name> -f <feature> --ver <version>';

  @override
  bool get featureShouldExists => true;

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final ModelParam model;
    try {
      model = ModelResolver.resolve(
        data: {...argResults?.toMap() ?? {}},
        feature: feature,
        isRemoval: true,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress(
      'Removing model "${model.modelName}" from feature "${feature.featureName}"...',
    );

    try {
      await _modelService.remove(
        model: model,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('Model "${model.modelName}" removed successfully!');

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Model Removal Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to remove model: $e');
      return errorSystem;
    }
  }
}
