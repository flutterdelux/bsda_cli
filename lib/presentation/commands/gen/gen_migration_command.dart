import '../../../../domain/params/backend_param.dart';
import '../../../../domain/params/migration_param.dart';
import '../../../../infrastructure/services/migration_service.dart';
import '../../../core/extensions/arg_results_x.dart';
import '../../resolvers/migration_resolver.dart';
import '../wrapper/workspace_guard_command.dart';

class GenMigrationCommand extends WorkspaceGuardCommand {
  final MigrationService _migrationService;

  GenMigrationCommand({
    required MigrationService migrationService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _migrationService = migrationService {
    argParser.addOption(
      MigrationResolverKeys.migration,
      abbr: 'm',
      help: 'Migration name in snake_case (e.g., create_notes_table).',
    );
  }

  @override
  String get name => 'migration';

  @override
  String get description => 'Generate a new timestamped SQL migration file.';

  @override
  String get invocation => 'bsda gen -m <migration_name>';

  @override
  Future<int> handle(BackendParam backend) async {
    final MigrationParam param;
    try {
      param = MigrationResolver.resolve(
        data: argResults?.toMap() ?? {},
        backend: backend,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress(
      'Generating migration "${param.migrationName}"...',
    );
    try {
      final fileName = await _migrationService.generate(
        migration: param,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('Migration "$fileName" generated successfully!');

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Migration Generation Report.',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail(
        'Failed to generate migration "${param.migrationName}": $e',
      );
      return errorSystem;
    }
  }
}
