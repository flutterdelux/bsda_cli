import '../enums/http_action.dart';
import 'feature_param.dart';

class SequenceParam extends FeatureParam {
  final String sequenceName;
  final HttpAction action;
  final String routePath;
  final bool isList;
  final String? modelName;
  final String? reqModelName;
  final bool withHurl;

  const SequenceParam({
    required this.sequenceName,
    required this.action,
    required this.routePath,
    required this.isList,
    this.modelName,
    this.reqModelName,
    this.withHurl = false,
    required super.featureName,
    required super.versionName,
    required super.backendName,
    required super.backendPath,
  });

  factory SequenceParam.fromFeature({
    required FeatureParam feature,
    required String sequenceName,
    required HttpAction action,
    required String routePath,
    required bool isList,
    String? modelName,
    String? reqModelName,
    bool withHurl = false,
  }) {
    return SequenceParam(
      sequenceName: sequenceName,
      action: action,
      routePath: routePath,
      isList: isList,
      modelName: modelName,
      reqModelName: reqModelName,
      withHurl: withHurl,
      featureName: feature.featureName,
      versionName: feature.versionName,
      backendName: feature.backendName,
      backendPath: feature.backendPath,
    );
  }
}
