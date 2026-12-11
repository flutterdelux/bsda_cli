import '../../../domain/params/backend_param.dart';
import '../../../infrastructure/services/maintenance/build_runner_service.dart';
import '../wrapper/maintenance_command.dart';

class DrbCommand extends MaintenanceCommand {
  final BuildRunnerService _buildRunnerService;

  DrbCommand({
    required super.configService,
    required super.logger,
    required super.directoryService,
    required super.reportService,
    required BuildRunnerService buildRunnerService,
  }) : _buildRunnerService = buildRunnerService;

  @override
  String get name => 'drb';

  @override
  String get description =>
      'Runs "dart run build_runner build --delete-conflicting-outputs --force-jit" in the backend.';

  @override
  String get invocation => 'bsda drb';

  @override
  Future<int> handleMaintenance(BackendParam backend) async {
    final progress = logger.progress('Executing build_runner...');

    try {
      await _buildRunnerService.runBuildRunner(
        backend.backendPath,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('build_runner completed successfully');
      return successCode;
    } catch (e) {
      progress.fail('Failed to run build_runner: $e');
      return errorSystem;
    }
  }
}
