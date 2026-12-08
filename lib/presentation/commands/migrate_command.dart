import '../../domain/params/backend_param.dart';
import '../../infrastructure/services/migration_service.dart';
import 'wrapper/workspace_guard_command.dart';

class MigrateCommand extends WorkspaceGuardCommand {
  final MigrationService _migrationService;

  MigrateCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
    required MigrationService migrationService,
  }) : _migrationService = migrationService;

  @override
  String get name => 'migrate';

  @override
  String get description =>
      'Run pending SQL migrations from migrations/ using project .env configuration.';

  @override
  String get invocation => 'bsda migrate';

  @override
  Future<int> handle(BackendParam backend) async {
    final progress = logger.progress('Running database migration...');
    try {
      await _migrationService.migrate(
        backend: backend,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('Database migration finished.');
      return successCode;
    } catch (e) {
      progress.fail('Failed to run migrations: $e');
      return errorSystem;
    }
  }
}
