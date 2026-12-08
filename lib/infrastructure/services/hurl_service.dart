import 'package:path/path.dart' as p;

import '../../core/extensions/hurl_param_x.dart';
import '../../domain/params/hurl_param.dart';
import 'env_loader_service.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/process_service.dart';

class HurlService {
  final EnvLoaderService _envLoaderService;
  final ProcessService _processService;
  final DirectoryService _directoryService;
  final FileService _fileService;

  const HurlService({
    required EnvLoaderService envLoaderService,
    required ProcessService processService,
    required DirectoryService directoryService,
    required FileService fileService,
  }) : _envLoaderService = envLoaderService,
       _processService = processService,
       _directoryService = directoryService,
       _fileService = fileService;

  Future<void> run({
    required HurlParam hurl,
    required Function(String) onProgress,
  }) async {
    try {
      await _processService.run('hurl', ['--version'], hurl.backendPath);
    } catch (_) {
      throw StateError(
        'Hurl is not installed or not available in PATH. '
        'Please install Hurl first (e.g., "brew install hurl" on macOS) and try again.',
      );
    }

    onProgress('Loading environment from .env...');
    final envPath = p.join(hurl.backendPath, '.env');
    final envVars = await _envLoaderService.loadFromFile(envPath);
    final rawHost = envVars['HOST'] ?? '0.0.0.0';
    final targetHost = rawHost == '0.0.0.0' ? 'localhost' : rawHost;
    final port = envVars['PORT'] ?? '8080';
    final host = 'http://$targetHost:$port';

    final targetPath = hurl.targetHurlPath;

    if (!await _fileService.exists(targetPath) &&
        !await _directoryService.exists(targetPath)) {
      throw StateError('No Hurl test target found at "$targetPath".');
    }

    onProgress('Running Hurl tests against $host...');
    await _processService.runStream('hurl', [
      '--test',
      if (hurl.isDetail) '--verbose',
      '--variable',
      'host=$host',
      targetPath,
    ], hurl.backendPath);
  }
}
