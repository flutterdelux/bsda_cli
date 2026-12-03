import 'backend_param.dart';

class MigrationParam extends BackendParam {
  final String migrationName;

  const MigrationParam({
    required super.backendName,
    required super.backendPath,
    required this.migrationName,
  });

  factory MigrationParam.fromBackend({
    required BackendParam backend,
    required String migrationName,
  }) {
    return MigrationParam(
      backendName: backend.backendName,
      backendPath: backend.backendPath,
      migrationName: migrationName,
    );
  }
}
