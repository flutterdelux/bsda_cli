import '../../../../domain/params/backend_param.dart';
import '../../../../domain/params/seed_param.dart';
import '../../../../infrastructure/services/seed_service.dart';
import '../../../core/extensions/arg_results_x.dart';
import '../../resolvers/seed_resolver.dart';
import '../wrapper/workspace_guard_command.dart';

class GenSeedCommand extends WorkspaceGuardCommand {
  final SeedService _seedService;

  GenSeedCommand({
    required SeedService seedService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _seedService = seedService {
    argParser.addOption(
      SeedResolverKeys.seed,
      help: 'Seed name in snake_case (e.g., initial_roles).',
    );
  }

  @override
  String get name => 'seed';

  @override
  String get description => 'Generate a SQL seed file.';

  @override
  String get invocation => 'bsda gen --seed <seed_name>';

  @override
  Future<int> handle(BackendParam backend) async {
    final SeedParam param;
    try {
      param = SeedResolver.resolve(
        data: argResults?.toMap() ?? {},
        backend: backend,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress('Generating seed "${param.seedName}"...');
    try {
      final fileName = await _seedService.generate(
        seed: param,
        onProgress: progress.update,
      );
      progress.complete('Seed "$fileName" generated successfully!');
      final reportBuffer = reportService.generateReport(
        operationLabel: 'Seed Generation Report.',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to generate seed "${param.seedName}": $e');
      return errorSystem;
    }
  }
}
