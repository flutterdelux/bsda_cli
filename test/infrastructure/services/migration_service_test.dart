import 'dart:io';

import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/migration_param.dart';
import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/migration_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _SpyProcessService extends ProcessService {
  String? executable;
  List<String>? arguments;
  Map<String, String>? environment;

  @override
  Future<void> runStream(
    String executable,
    List<String> arguments,
    String workingDirPath, {
    Map<String, String>? environment,
  }) async {
    this.executable = executable;
    this.arguments = arguments;
    this.environment = environment;
  }
}

void main() {
  group('MigrationService', () {
    late Directory tempDir;
    late _SpyProcessService spyProcess;
    late MigrationService migrationService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp(
        'migration_service_test_',
      );
      final dirService = DirectoryService();
      spyProcess = _SpyProcessService();
      migrationService = MigrationService(
        directoryService: dirService,
        fileService: fileService,
        reportService: OperationReportService(directoryService: dirService),
        envLoaderService: EnvLoaderService(fileService: fileService),
        processService: spyProcess,
      );
      await fileService.writeAsString(
        path: p.join(tempDir.path, '.env'),
        content: 'DB_NAME=delux_pos_db\n',
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a MigrationParam, '
        'When generate is called, '
        'Then creates timestamped .sql file inside migrations directory'
        '', () async {
      final param = MigrationParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        migrationName: 'create_notes_table',
      );

      final fileName = await migrationService.generate(
        migration: param,
        onProgress: (_) {},
      );

      expect(fileName, matches(RegExp(r'^\d{14}_create_notes_table\.sql$')));
      final createdFile = File(p.join(tempDir.path, 'migrations', fileName));
      expect(await createdFile.exists(), isTrue);
      expect(
        await createdFile.readAsString(),
        equals('-- Migration: $fileName\n\n'),
      );
    });

    test(''
        'Given a target migration path, '
        'When remove is called, '
        'Then runs dart run bin/rm_migrate.dart with loaded .env variables'
        '', () async {
      final backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
      );

      await migrationService.remove(
        backend: backend,
        target: 'migrations/20261210_create_notes_table.sql',
        onProgress: (_) {},
      );

      expect(spyProcess.executable, equals('dart'));
      expect(
        spyProcess.arguments,
        equals([
          'run',
          p.join('bin', 'rm_migrate.dart'),
          'migrations/20261210_create_notes_table.sql',
        ]),
      );
      expect(spyProcess.environment?['DB_NAME'], equals('delux_pos_db'));
    });

    test(''
        'Given a BackendParam, '
        'When migrate is called, '
        'Then runs dart run bin/migrate.dart with loaded .env variables'
        '', () async {
      final backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
      );

      await migrationService.migrate(backend: backend, onProgress: (_) {});

      expect(spyProcess.executable, equals('dart'));
      expect(
        spyProcess.arguments,
        equals(['run', p.join('bin', 'migrate.dart')]),
      );
      expect(spyProcess.environment?['DB_NAME'], equals('delux_pos_db'));
    });

    test(
      'fresh/seed/force flags are forwarded to the generated runner',
      () async {
        final backend = BackendParam(
          backendName: 'delux_pos',
          backendPath: tempDir.path,
        );

        await migrationService.migrate(
          backend: backend,
          onProgress: (_) {},
          fresh: true,
          seed: true,
          force: true,
        );

        expect(
          spyProcess.arguments,
          equals([
            'run',
            p.join('bin', 'migrate.dart'),
            '--fresh',
            '--seed',
            '--force',
          ]),
        );
      },
    );
  });
}
