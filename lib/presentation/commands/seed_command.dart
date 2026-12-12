import '../../domain/params/backend_param.dart';
import '../../infrastructure/services/seed_service.dart';
import 'wrapper/workspace_guard_command.dart';

class SeedCommand extends WorkspaceGuardCommand {
  final SeedService _seedService;

  SeedCommand({
    required SeedService seedService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _seedService = seedService;

  @override
  String get name => 'seed';

  @override
  String get description => 'Run pending SQL seed files.';

  @override
  String get invocation => 'bsda seed';

  @override
  Future<int> handle(BackendParam backend) async {
    final progress = logger.progress('Running database seeds...');
    try {
      await _seedService.seed(backend: backend, onProgress: progress.update);
      progress.complete('Database seeding finished.');
      return successCode;
    } catch (e) {
      progress.fail('Failed to run database seeds: $e');
      return errorSystem;
    }
  }
}
