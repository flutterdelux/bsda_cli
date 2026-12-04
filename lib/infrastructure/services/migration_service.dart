import 'dart:io';
import 'package:path/path.dart' as p;

import '../../core/extensions/migration_param_x.dart';
import '../../domain/params/migration_param.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/operation_report_service.dart';

class MigrationService {
  final DirectoryService _directoryService;
  final FileService _fileService;
  final OperationReportService _reportService;

  const MigrationService({
    required DirectoryService directoryService,
    required FileService fileService,
    required OperationReportService reportService,
  }) : _directoryService = directoryService,
       _fileService = fileService,
       _reportService = reportService;

  Future<String> generate({
    required MigrationParam migration,
    required Function(String) onProgress,
  }) async {
    onProgress('Checking migrations directory...');
    await _directoryService.create(migration.migrationsDir);

    final nextNumber = await _resolveNextSequence(migration.migrationsDir);
    final paddedNumber = nextNumber.toString().padLeft(3, '0');
    final fileName = '${paddedNumber}_${migration.migrationName}.sql';
    final filePath = p.join(migration.migrationsDir, fileName);

    onProgress('Creating migration file "$fileName"...');
    await _fileService.writeAsString(
      path: filePath,
      content: '-- Migration: $fileName\n\n',
    );
    _reportService.addCreated(filePath);

    return fileName;
  }

  Future<int> _resolveNextSequence(String migrationsDir) async {
    final dir = Directory(migrationsDir);
    if (!await dir.exists()) return 1;

    int maxNum = 0;
    final prefixRegex = RegExp(r'^(\d+)_.*\.sql$');

    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      final match = prefixRegex.firstMatch(name);
      if (match != null) {
        final num = int.tryParse(match.group(1)!) ?? 0;
        if (num > maxNum) maxNum = num;
      }
    }

    return maxNum + 1;
  }
}
