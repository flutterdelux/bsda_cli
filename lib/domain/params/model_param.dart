import '../models/prop_model.dart';
import 'feature_param.dart';

class ModelParam extends FeatureParam {
  /// e.g., note, create_note_request, user_profile
  final String modelName;
  final List<PropModel> props;

  const ModelParam({
    required this.modelName,
    required this.props,
    required super.featureName,
    required super.versionName,
    required super.backendName,
    required super.backendPath,
  });

  factory ModelParam.fromFeature({
    required FeatureParam feature,
    required String modelName,
    required List<PropModel> props,
  }) {
    return ModelParam(
      modelName: modelName,
      props: props,
      featureName: feature.featureName,
      versionName: feature.versionName,
      backendName: feature.backendName,
      backendPath: feature.backendPath,
    );
  }
}
