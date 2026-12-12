import 'dart:io';

import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/seed_param.dart';
import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/seed_service.dart';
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
  group('SeedService', () {
    late Directory tempDir;
    late _SpyProcessService process;
    late SeedService service;
    late FileService files;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('seed_service_test_');
      final directories = DirectoryService();
      files = FileService();
      process = _SpyProcessService();
      service = SeedService(
        directoryService: directories,
        fileService: files,
        reportService: OperationReportService(directoryService: directories),
        envLoaderService: EnvLoaderService(fileService: files),
        processService: process,
      );
      await files.writeAsString(
        path: p.join(tempDir.path, '.env'),
        content: 'DB_NAME=notes_db\n',
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    test(
      'generates a named SQL seed without overwriting an existing file',
      () async {
        final param = SeedParam(
          backendName: 'notes_api',
          backendPath: tempDir.path,
          seedName: 'initial_roles',
        );

        final name = await service.generate(seed: param, onProgress: (_) {});
        final file = File(p.join(tempDir.path, 'seeds', 'initial_roles.sql'));

        expect(name, 'initial_roles.sql');
        expect(await file.readAsString(), '-- Seed: initial_roles.sql\n\n');
        await expectLater(
          service.generate(seed: param, onProgress: (_) {}),
          throwsA(isA<StateError>()),
        );
      },
    );

    test('runs bin/seed.dart with the loaded environment', () async {
      await service.seed(
        backend: BackendParam(
          backendName: 'notes_api',
          backendPath: tempDir.path,
        ),
        onProgress: (_) {},
      );

      expect(process.executable, 'dart');
      expect(process.arguments, ['run', p.join('bin', 'seed.dart')]);
      expect(process.environment?['DB_NAME'], 'notes_db');
    });

    test('runs bin/rm_seed.dart with the requested seed name', () async {
      await service.remove(
        backend: BackendParam(
          backendName: 'notes_api',
          backendPath: tempDir.path,
        ),
        target: 'initial_roles',
        onProgress: (_) {},
      );

      expect(process.executable, 'dart');
      expect(process.arguments, [
        'run',
        p.join('bin', 'rm_seed.dart'),
        'initial_roles',
      ]);
      expect(process.environment?['DB_NAME'], 'notes_db');
    });
  });
}
