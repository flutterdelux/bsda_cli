import '../../core/constants/rules.dart';
import '../../domain/params/feature_param.dart';
import '../../domain/params/version_param.dart';

abstract final class FeatureResolverKeys {
  /// `feature`
  static const feature = 'feature';
}

abstract final class FeatureResolver {
  static FeatureParam resolve({
    required Map<String, dynamic> data,
    required VersionParam version,
  }) {
    final rawFeature = data[FeatureResolverKeys.feature];
    if (rawFeature == null) {
      throw const FormatException('Feature name is required.');
    }
    if (rawFeature is! String) {
      throw const FormatException('Feature name must be String type.');
    }

    final featureName = rawFeature.trim();
    if (!Rules.featureRegExp.hasMatch(featureName)) {
      throw FormatException(
        'Invalid feature name format: "$featureName".\n'
        '${Rules.featureDescription}',
      );
    }

    return FeatureParam.fromVersion(version: version, featureName: featureName);
  }
}
