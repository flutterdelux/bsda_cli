import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/presentation/commands/wrapper/version_gate_command.dart';

import '../../../infrastructure/services/version_service.dart';

class GenVersionCommand extends VersionGateCommand {
  final VersionService _versionService;

  GenVersionCommand({
    required VersionService versionService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _versionService = versionService;

  @override
  String get name => 'version';

  @override
  String get description => 'Generate a new API version structure (e.g., v1).';

  @override
  bool get versionShouldExists => false;

  @override
  String get invocation => 'bsda gen --version <v1>';

  @override
  Future<int> handleVersionGate(VersionParam version) async {
    final progress = logger.progress(
      'Generating version "${version.versionName}"',
    );
    try {
      await _versionService.generate(
        version: version,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete(
        'Version "${version.versionName}" generated successfully!',
      );

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Version Generation Report.',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to generate version "${version.versionName}": $e');
      return errorSystem;
    }
  }
}
