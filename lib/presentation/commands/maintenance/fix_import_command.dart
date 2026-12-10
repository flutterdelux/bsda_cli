import '../../../domain/params/backend_param.dart';
import '../../../infrastructure/services/maintenance/fix_import_service.dart';
import '../wrapper/maintenance_command.dart';

class FixImportCommand extends MaintenanceCommand {
  final FixImportService _fixImportService;

  FixImportCommand({
    required super.configService,
    required super.logger,
    required super.directoryService,
    required super.reportService,
    required FixImportService fixImportService,
  }) : _fixImportService = fixImportService;

  @override
  String get name => 'fix-import';

  @override
  String get description => 'Fixes and organizes imports in the backend.';

  @override
  String get invocation => 'bsda fix-import';

  @override
  Future<int> handleMaintenance(BackendParam backend) async {
    final progress = logger.progress('Fixing imports...');

    try {
      await _fixImportService.fixImport(
        backend.backendPath,
        onProgress: (msg) => progress.update(msg),
      );

      progress.complete('Imports successfully fixed');
      return successCode;
    } catch (e) {
      progress.fail('Failed to fix imports: $e');
      return errorSystem;
    }
  }
}
