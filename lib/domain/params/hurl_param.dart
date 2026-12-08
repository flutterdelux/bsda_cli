import 'backend_param.dart';

class HurlParam extends BackendParam {
  final String? versionName;
  final String? featureName;
  final bool isDetail;

  const HurlParam({
    required super.backendName,
    required super.backendPath,
    this.versionName,
    this.featureName,
    this.isDetail = false,
  });

  factory HurlParam.fromBackend({
    required BackendParam backend,
    String? versionName,
    String? featureName,
    bool isDetail = false,
  }) {
    return HurlParam(
      backendName: backend.backendName,
      backendPath: backend.backendPath,
      versionName: versionName,
      featureName: featureName,
      isDetail: isDetail,
    );
  }
}
