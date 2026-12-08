import 'package:path/path.dart' as p;

import '../../core/extensions/backend_param_x.dart';
import '../../domain/params/backend_param.dart';
import 'env_loader_service.dart';
import 'helpers/process_service.dart';

class ServeService {
  final EnvLoaderService _envLoaderService;
  final ProcessService _processService;

  const ServeService({
    required EnvLoaderService envLoaderService,
    required ProcessService processService,
  }) : _envLoaderService = envLoaderService,
       _processService = processService;

  Future<void> serve({
    required BackendParam backend,
    required Function(String) onProgress,
  }) async {
    onProgress('Loading environment...');
    final envPath = p.join(backend.backendPath, '.env');
    final envVars = await _envLoaderService.loadFromFile(envPath);
    final relativeServerScript = p.relative(
      backend.serverPath,
      from: backend.backendPath,
    );

    onProgress('Starting server...');
    await _processService.runStream(
      'dart',
      ['run', relativeServerScript],
      backend.backendPath,
      environment: envVars,
    );
  }
}
