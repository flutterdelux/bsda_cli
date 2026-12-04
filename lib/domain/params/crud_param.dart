import 'feature_param.dart';

class CrudParam extends FeatureParam {
  final String modelName;

  const CrudParam({
    required this.modelName,
    required super.featureName,
    required super.versionName,
    required super.backendName,
    required super.backendPath,
  });

  factory CrudParam.fromFeature({
    required FeatureParam feature,
    required String modelName,
  }) {
    return CrudParam(
      modelName: modelName,
      featureName: feature.featureName,
      versionName: feature.versionName,
      backendName: feature.backendName,
      backendPath: feature.backendPath,
    );
  }
}
