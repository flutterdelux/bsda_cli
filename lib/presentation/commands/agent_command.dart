import '../../domain/params/backend_param.dart';
import '../../infrastructure/services/agent_service.dart';
import 'wrapper/workspace_guard_command.dart';

class AgentCommand extends WorkspaceGuardCommand {
  final AgentService _agentService;

  AgentCommand({
    required AgentService agentService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _agentService = agentService;

  @override
  String get name => 'agent';

  @override
  String get description =>
      'Downloads and sets up BSDA architecture & CLI documentation bundles for IDE AI agents.';

  @override
  String get invocation => 'bsda $name';

  @override
  Future<int> handle(BackendParam backend) async {
    final rest = argResults?.rest ?? [];
    if (rest.isNotEmpty) {
      logger.error('Invalid command.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress(
      'Setting up BSDA AI agent context bundles...',
    );

    try {
      await _agentService.synchronize(
        backend: backend,
        onProgress: (msg) => progress.update(msg),
      );

      progress.update('Generating report...');
      final reportBuffer = reportService.generateReport(
        operationLabel: 'AI Agent Setup Summary',
      );

      progress.complete(
        'BSDA AI agent context successfully installed (AGENTS.md, .bsda/architecture/, .bsda/cli/)!',
      );

      logger.log(reportBuffer.toString());

      return successCode;
    } catch (e) {
      progress.fail('Failed to setup BSDA AI agent context: $e');
      return errorSystem;
    }
  }
}
