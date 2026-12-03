import 'package:bsda_cli/core/extensions/feature_param_x.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/presentation/commands/wrapper/version_gate_command.dart';

import '../../../core/extensions/arg_results_x.dart';
import '../../resolvers/feature_resolver.dart';

abstract class FeatureGateCommand extends VersionGateCommand {
  FeatureGateCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) {
    argParser.addOption(
      FeatureResolverKeys.feature,
      abbr: 'f',
      help: 'Feature name in snake_case (e.g., notes, users).',
    );
  }

  @override
  bool get versionShouldExists => true;

  @override
  Future<int> handleVersionGate(VersionParam version) async {
    FeatureParam feature;
    try {
      feature = FeatureResolver.resolve(
        data: argResults?.toMap() ?? {},
        version: version,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final featureFound = await directoryService.exists(feature.featurePath);

    if (featureShouldExists && !featureFound) {
      logger.error(
        'Feature "${feature.featureName}" not found at ${feature.featurePath}',
      );
      return errorUsage;
    }

    if (!featureShouldExists && featureFound) {
      logger.error(
        'Feature "${feature.featureName}" already exists at ${feature.featurePath}',
      );
      return errorUsage;
    }

    return handleFeatureGate(feature);
  }

  bool get featureShouldExists;

  Future<int> handleFeatureGate(FeatureParam feature);
}
