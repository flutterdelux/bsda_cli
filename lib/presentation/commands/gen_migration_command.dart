import 'package:bsda_cli/core/extensions/arg_results_x.dart';

import '../../../domain/params/backend_param.dart';
import '../../../infrastructure/services/migration_service.dart';
import '../resolvers/migration_resolver.dart';
import 'wrapper/workspace_guard_command.dart';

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
      mandatory: true,
      help: 'Migration name in snake_case (e.g., create_notes_table).',
    );
  }

  @override
  String get name => 'migration';

  @override
  String get description => 'Generate a new numbered SQL migration file.';

  @override
  String get invocation => 'bsda gen -m <migration_name>';

  @override
  Future<int> handle(BackendParam backend) async {
    final param = MigrationResolver.resolve(argResults?.toMap() ?? {}, backend);

    final progress = logger.progress(
      'Generating migration "${param.migrationName}"',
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
