import '../../../domain/params/version_param.dart';
import '../../../infrastructure/services/version_service.dart';
import '../wrapper/version_gate_command.dart';

class RmVersionCommand extends VersionGateCommand {
  final VersionService _versionService;

  RmVersionCommand({
    required VersionService versionService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _versionService = versionService;

  @override
  String get name => 'version';

  @override
  String get description =>
      'Removes an API version directory and unregisters its server bindings.';

  @override
  String get invocation => 'bsda rm --ver <version>';

  @override
  bool get versionShouldExists => true;

  @override
  Future<int> handleVersionGate(VersionParam version) async {
    final progress = logger.progress(
      'Removing API version "${version.versionName}"...',
    );

    try {
      await _versionService.remove(
        version: version,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete(
        'API version "${version.versionName}" removed successfully!',
      );

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Version Removal Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to remove version: $e');
      return errorSystem;
    }
  }
}
