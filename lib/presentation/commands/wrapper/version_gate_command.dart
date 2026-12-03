import 'package:bsda_cli/core/extensions/version_param_x.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/presentation/resolvers/version_resolver.dart';

import '../../../core/extensions/arg_results_x.dart';
import '../../../domain/params/backend_param.dart';
import 'workspace_guard_command.dart';

abstract class VersionGateCommand extends WorkspaceGuardCommand {
  VersionGateCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) {
    argParser.addOption(
      VersionResolverKeys.version,
      help: 'API version name (e.g., v1, v2).',
    );
  }

  @override
  Future<int> handle(BackendParam backend) async {
    final rest = argResults?.rest ?? [];
    if (rest.isNotEmpty) {
      logger.error('Invalid command.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    VersionParam version;
    try {
      version = VersionResolver.resolve(
        data: argResults?.toMap() ?? {},
        backend: backend,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final versionFound = await directoryService.exists(version.versionPath);

    if (versionShouldExists && !versionFound) {
      logger.error(
        'Version "${version.versionName}" not found at ${version.versionPath}',
      );
      return errorUsage;
    }

    if (!versionShouldExists && versionFound) {
      logger.error(
        'Version "${version.versionName}" already exists at ${version.versionPath}',
      );
      return errorUsage;
    }

    return handleVersionGate(version);
  }

  bool get versionShouldExists;

  Future<int> handleVersionGate(VersionParam version);
}
