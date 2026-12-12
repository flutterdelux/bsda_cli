import 'package:path/path.dart' as p;

import '../../core/extensions/backend_param_x.dart';
import '../../core/extensions/seed_param_x.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/seed_param.dart';
import 'env_loader_service.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/operation_report_service.dart';
import 'helpers/process_service.dart';

class SeedService {
  final DirectoryService _directoryService;
  final FileService _fileService;
  final OperationReportService _reportService;
  final EnvLoaderService _envLoaderService;
  final ProcessService _processService;

  const SeedService({
    required DirectoryService directoryService,
    required FileService fileService,
    required OperationReportService reportService,
    required EnvLoaderService envLoaderService,
    required ProcessService processService,
  }) : _directoryService = directoryService,
       _fileService = fileService,
       _reportService = reportService,
       _envLoaderService = envLoaderService,
       _processService = processService;

  Future<String> generate({
    required SeedParam seed,
    required Function(String) onProgress,
  }) async {
    onProgress('Checking seeds directory...');
    await _directoryService.create(seed.seedsDir);

    final path = seed.seedPath;
    if (await _fileService.exists(path)) {
      throw StateError('Seed file already exists at $path.');
    }

    onProgress('Creating seed file "${seed.seedFileName}"...');
    await _fileService.writeAsString(
      path: path,
      content: '-- Seed: ${seed.seedFileName}\n\n',
    );
    _reportService.addCreated(path);
    return seed.seedFileName;
  }

  Future<void> remove({
    required BackendParam backend,
    required String target,
    required Function(String) onProgress,
  }) async {
    onProgress('Loading environment...');
    final envVars = await _envLoaderService.loadFromFile(
      p.join(backend.backendPath, '.env'),
    );
    final relativeScript = p.relative(
      backend.rmSeedPath,
      from: backend.backendPath,
    );

    onProgress('Checking and removing seed "$target"...');
    await _processService.runStream(
      'dart',
      ['run', relativeScript, target],
      backend.backendPath,
      environment: envVars,
    );
  }

  Future<void> seed({
    required BackendParam backend,
    required Function(String) onProgress,
  }) async {
    onProgress('Loading environment...');
    final envVars = await _envLoaderService.loadFromFile(
      p.join(backend.backendPath, '.env'),
    );
    final relativeScript = p.relative(
      backend.seedPath,
      from: backend.backendPath,
    );

    onProgress('Processing database seeds...');
    await _processService.runStream(
      'dart',
      ['run', relativeScript],
      backend.backendPath,
      environment: envVars,
    );
  }
}
