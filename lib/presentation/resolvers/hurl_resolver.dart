import '../../core/constants/rules.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/hurl_param.dart';
import 'feature_resolver.dart';
import 'version_resolver.dart';

abstract final class HurlResolverKeys {
  /// `ver`
  static const version = VersionResolverKeys.version;

  /// `feature`
  static const feature = FeatureResolverKeys.feature;

  /// `detail`
  static const isDetail = 'detail';
}

abstract final class HurlResolver {
  static HurlParam resolve({
    required Map<String, dynamic> data,
    required BackendParam backend,
  }) {
    // ============ version ============
    String? versionName;
    final rawVersion = data[HurlResolverKeys.version];
    if (rawVersion != null) {
      if (rawVersion is! String) {
        throw const FormatException('Version name must be String type.');
      }
      final trimmedVer = rawVersion.trim().toLowerCase();
      if (trimmedVer.isNotEmpty) {
        if (!Rules.versionRegExp.hasMatch(trimmedVer)) {
          throw FormatException(
            'Invalid version format: "$trimmedVer". '
            'Must match pattern like "v1", "v2", etc.',
          );
        }
        versionName = trimmedVer;
      }
    }

    // ============ feature ============
    String? featureName;
    final rawFeature = data[HurlResolverKeys.feature];
    if (rawFeature != null) {
      if (rawFeature is! String) {
        throw const FormatException('Feature name must be String type.');
      }
      final trimmedFeature = rawFeature.trim();
      if (trimmedFeature.isNotEmpty) {
        if (!Rules.featureRegExp.hasMatch(trimmedFeature)) {
          throw FormatException(
            'Invalid feature name format: "$trimmedFeature".\n'
            '${Rules.featureDescription}',
          );
        }
        featureName = trimmedFeature;
      }
    }

    if (featureName != null && versionName == null) {
      throw const FormatException(
        'Feature name requires a target version to be specified.',
      );
    }

    final isDetail = data[HurlResolverKeys.isDetail] == true;

    return HurlParam.fromBackend(
      backend: backend,
      versionName: versionName,
      featureName: featureName,
      isDetail: isDetail,
    );
  }
}
