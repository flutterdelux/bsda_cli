import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/presentation/commands/wrapper/feature_gate_command.dart';

import '../../../infrastructure/services/feature_service.dart';

class GenFeatureCommand extends FeatureGateCommand {
  final FeatureService _featureService;

  GenFeatureCommand({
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
      'Generate a feature (handlers, services, repositories, models) inside a version.';

  @override
  bool get featureShouldExists => false;

  @override
  String get invocation => 'bsda gen --version <v1> -f <feature>';

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final progress = logger.progress(
      'Generating feature "${feature.featureName}"',
    );
    try {
      await _featureService.generate(
        feature: feature,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete(
        'Feature "${feature.featureName}" generated successfully!',
      );

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Feature Generation Report.',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to generate feature "${feature.featureName}": $e');
      return errorSystem;
    }
  }
}
