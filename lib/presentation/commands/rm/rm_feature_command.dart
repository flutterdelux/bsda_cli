import '../../../domain/params/feature_param.dart';
import '../../../infrastructure/services/feature_service.dart';
import '../wrapper/feature_gate_command.dart';

class RmFeatureCommand extends FeatureGateCommand {
  final FeatureService _featureService;

  RmFeatureCommand({
    required FeatureService featureService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _featureService = featureService;

  @override
  String get name => 'feature';

  @override
  String get description =>
      'Removes a feature folder and unregisters its DI and router bindings.';

  @override
  String get invocation => 'bsda rm -f <feature> --ver <version>';

  @override
  bool get featureShouldExists => true;

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final progress = logger.progress(
      'Removing feature "${feature.featureName}" from "${feature.versionName}"...',
    );

    try {
      await _featureService.remove(
        feature: feature,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete(
        'Feature "${feature.featureName}" removed successfully!',
      );

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Feature Removal Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to remove feature: $e');
      return errorSystem;
    }
  }
}
