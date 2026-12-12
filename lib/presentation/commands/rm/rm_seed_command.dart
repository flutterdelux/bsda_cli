import '../../../core/constants/rules.dart';
import '../../../domain/params/backend_param.dart';
import '../../../infrastructure/services/seed_service.dart';
import '../../resolvers/seed_resolver.dart';
import '../wrapper/workspace_guard_command.dart';

class RmSeedCommand extends WorkspaceGuardCommand {
  final SeedService _seedService;

  RmSeedCommand({
    required SeedService seedService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _seedService = seedService {
    argParser.addOption(
      SeedResolverKeys.seed,
      help: 'Name of the unapplied seed to remove.',
    );
  }

  @override
  String get name => 'seed';

  @override
  String get description =>
      'Remove a seed file after verifying it has not been applied.';

  @override
  String get invocation => 'bsda rm --seed <seed_name>';

  @override
  Future<int> handle(BackendParam backend) async {
    final target = argResults?[SeedResolverKeys.seed] as String?;
    if (target == null || target.trim().isEmpty) {
      logger.error('Seed name is required.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final name = target.trim();
    if (!Rules.seedRegExp.hasMatch(name)) {
      logger.error(
        'Invalid seed name format: "$name". ${Rules.seedDescription}',
      );
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress('Removing seed "$name"...');
    try {
      await _seedService.remove(
        backend: backend,
        target: name,
        onProgress: progress.update,
      );
      progress.complete('Seed removal completed!');
      return successCode;
    } catch (e) {
      progress.fail('$e');
      return errorSystem;
    }
  }
}
