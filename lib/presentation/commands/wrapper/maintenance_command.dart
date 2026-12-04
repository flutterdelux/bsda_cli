import '../../../domain/params/backend_param.dart';
import 'workspace_guard_command.dart';

abstract class MaintenanceCommand extends WorkspaceGuardCommand {
  MaintenanceCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  });

  @override
  Future<int> handle(BackendParam backend) async {
    final rest = argResults?.rest ?? [];
    if (rest.isNotEmpty) {
      logger.error('Invalid command.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    return handleMaintenance(backend);
  }

  Future<int> handleMaintenance(BackendParam backend);
}
