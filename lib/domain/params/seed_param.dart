import 'backend_param.dart';

class SeedParam extends BackendParam {
  final String seedName;

  const SeedParam({
    required super.backendName,
    required super.backendPath,
    required this.seedName,
  });

  factory SeedParam.fromBackend({
    required BackendParam backend,
    required String seedName,
  }) {
    return SeedParam(
      backendName: backend.backendName,
      backendPath: backend.backendPath,
      seedName: seedName,
    );
  }
}
