import '../../../domain/params/backend_param.dart';
import '../../../infrastructure/services/migration_service.dart';
import '../../resolvers/migration_resolver.dart';
import '../wrapper/workspace_guard_command.dart';

class RmMigrationCommand extends WorkspaceGuardCommand {
  final MigrationService _migrationService;

  RmMigrationCommand({
    required MigrationService migrationService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _migrationService = migrationService {
    argParser.addOption(
      MigrationResolverKeys.migration,
      abbr: 'm',
      help:
          'Relative path or filename of the unapplied .sql migration to remove.',
    );
  }

  @override
  String get name => 'migration';

  @override
  String get description =>
      'Removes an unapplied SQL migration file after verifying schema_migrations.';

  @override
  String get invocation => 'bsda rm -m <migrations/file.sql>';

  @override
  Future<int> handle(BackendParam backend) async {
    final target = argResults?[MigrationResolverKeys.migration] as String?;
    if (target == null || target.trim().isEmpty) {
      logger.error('Migration path or filename is required.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress('Removing migration "$target"...');

    try {
      await _migrationService.remove(
        target: target,
        backend: backend,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('Migration removal completed!');
      return successCode;
    } catch (e) {
      progress.fail('$e');
      return errorSystem;
    }
  }
}
