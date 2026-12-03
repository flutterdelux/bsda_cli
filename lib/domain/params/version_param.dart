import 'backend_param.dart';

class VersionParam extends BackendParam {
  final String versionName;

  const VersionParam({
    required super.backendName,
    required super.backendPath,
    required this.versionName,
  });

  factory VersionParam.fromBackend({
    required BackendParam backend,
    required String versionName,
  }) {
    return VersionParam(
      backendName: backend.backendName,
      backendPath: backend.backendPath,
      versionName: versionName,
    );
  }
}
