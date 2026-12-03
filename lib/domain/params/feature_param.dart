import 'version_param.dart';

class FeatureParam extends VersionParam {
  final String featureName;

  const FeatureParam({
    required super.backendName,
    required super.backendPath,
    required super.versionName,
    required this.featureName,
  });

  factory FeatureParam.fromVersion({
    required VersionParam version,
    required String featureName,
  }) {
    return FeatureParam(
      backendName: version.backendName,
      backendPath: version.backendPath,
      versionName: version.versionName,
      featureName: featureName,
    );
  }
}
