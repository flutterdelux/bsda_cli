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
  }) : _migrationService = migrationService {
    argParser
      ..addFlag(
        'fresh',
        negatable: false,
        help: 'Drop and recreate the public schema before applying migrations.',
      )
      ..addFlag(
        'seed',
        negatable: false,
        help: 'Run pending seeds after migrations.',
      )
      ..addFlag(
        'force',
        negatable: false,
        help: 'Allow --fresh when IS_PROD=true in .env.',
      );
  }

  @override
  String get name => 'migrate';

  @override
  String get description =>
      'Run pending SQL migrations from migrations/ using project .env configuration.';

  @override
  String get invocation => 'bsda migrate [--fresh] [--seed] [--force]';

  @override
  Future<int> handle(BackendParam backend) async {
    final fresh = argResults?['fresh'] as bool? ?? false;
    final seed = argResults?['seed'] as bool? ?? false;
    final force = argResults?['force'] as bool? ?? false;

    if (force && !fresh) {
      logger.error('--force can only be used together with --fresh.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress(
      fresh
          ? 'Resetting database and running migrations...'
          : 'Running database migration...',
    );
    try {
      await _migrationService.migrate(
        backend: backend,
        onProgress: (msg) => progress.update(msg),
        fresh: fresh,
        seed: seed,
        force: force,
      );
      progress.complete(
        seed
            ? 'Database migrations and seeds finished.'
            : 'Database migration finished.',
      );
      return successCode;
    } catch (e) {
      progress.fail('Failed to run migrations: $e');
      return errorSystem;
    }
  }
}
