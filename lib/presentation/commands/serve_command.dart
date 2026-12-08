import '../../domain/params/backend_param.dart';
import '../../infrastructure/services/serve_service.dart';
import 'wrapper/workspace_guard_command.dart';

class ServeCommand extends WorkspaceGuardCommand {
  final ServeService _serveService;

  ServeCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
    required ServeService serveService,
  }) : _serveService = serveService;

  @override
  String get name => 'serve';

  @override
  String get description =>
      'Start the local Shelf HTTP server using project .env configuration.';

  @override
  String get invocation => 'bsda serve';

  @override
  Future<int> handle(BackendParam backend) async {
    logger.info('Starting local backend server...');
    try {
      await _serveService.serve(
        backend: backend,
        onProgress: (msg) => logger.info(msg),
      );
      return successCode;
    } catch (e) {
      logger.error('Server stopped with error: $e');
      return errorSystem;
    }
  }
}
