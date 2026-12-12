import 'package:path/path.dart' as p;

import '../../core/extensions/backend_param_x.dart';
import '../../core/extensions/migration_param_x.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/migration_param.dart';
import 'env_loader_service.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/operation_report_service.dart';
import 'helpers/process_service.dart';

class MigrationService {
  final DirectoryService _directoryService;
  final FileService _fileService;
  final OperationReportService _reportService;
  final EnvLoaderService _envLoaderService;
  final ProcessService _processService;

  const MigrationService({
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
    required MigrationParam migration,
    required Function(String) onProgress,
  }) async {
    onProgress('Checking migrations directory...');
    await _directoryService.create(migration.migrationsDir);

    final timestamp = _generateTimestampPrefix();
    final fileName = '${timestamp}_${migration.migrationName}.sql';
    final filePath = p.join(migration.migrationsDir, fileName);

    onProgress('Creating migration file "$fileName"...');
    await _fileService.writeAsString(
      path: filePath,
      content: '-- Migration: $fileName\n\n',
    );
    _reportService.addCreated(filePath);

    return fileName;
  }

  Future<void> remove({
    required BackendParam backend,
    required String target,
    required Function(String) onProgress,
  }) async {
    onProgress('Loading environment...');
    final envPath = p.join(backend.backendPath, '.env');
    final envVars = await _envLoaderService.loadFromFile(envPath);
    final relativeScript = p.relative(
      backend.rmMigratePath,
      from: backend.backendPath,
    );

    onProgress('Checking and removing migration "$target"...');
    await _processService.runStream(
      'dart',
      ['run', relativeScript, target],
      backend.backendPath,
      environment: envVars,
    );
  }

  Future<void> migrate({
    required BackendParam backend,
    required Function(String) onProgress,
    bool fresh = false,
    bool seed = false,
    bool force = false,
  }) async {
    onProgress('Loading environment...');
    final envPath = p.join(backend.backendPath, '.env');
    final envVars = await _envLoaderService.loadFromFile(envPath);
    final relativeMigrateScript = p.relative(
      backend.migratePath,
      from: backend.backendPath,
    );

    final args = <String>['run', relativeMigrateScript];
    if (fresh) args.add('--fresh');
    if (seed) args.add('--seed');
    if (force) args.add('--force');

    onProgress(
      fresh
          ? 'Resetting database and processing migrations...'
          : 'Processing migrate...',
    );
    await _processService.runStream(
      'dart',
      args,
      backend.backendPath,
      environment: envVars,
    );
  }

  String _generateTimestampPrefix() {
    final now = DateTime.now().toUtc();
    String two(int n) => n.toString().padLeft(2, '0');

    return '${now.year}'
        '${two(now.month)}'
        '${two(now.day)}'
        '${two(now.hour)}'
        '${two(now.minute)}'
        '${two(now.second)}';
  }
}
