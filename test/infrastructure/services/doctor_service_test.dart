import 'dart:io';

import 'package:bsda_cli/core/constants/cli_info.dart';
import 'package:bsda_cli/infrastructure/services/doctor_service.dart';
import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _SpyProcessService extends ProcessService {
  final Set<String> failingExecutables;

  _SpyProcessService({this.failingExecutables = const {}});

  @override
  Future<ProcessResult> run(
    String executable,
    List<String> arguments,
    String workingDirPath,
  ) async {
    if (failingExecutables.contains(executable)) {
      throw Exception('$executable unavailable');
    }
    return ProcessResult(0, 0, '$executable 1.0.0 (stable)', '');
  }
}

void main() {
  group('DoctorService', () {
    late Directory tempDir;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('doctor_service_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a directory outside BSDA workspace and missing optional hurl CLI, '
        'When runDiagnostics is called, '
        'Then passes critical checks and emits warnings for optional hurl and non-workspace'
        '', () async {
      final doctor = DoctorService(
        processService: _SpyProcessService(failingExecutables: {'hurl'}),
        fileService: fileService,
        envLoaderService: EnvLoaderService(fileService: fileService),
      );

      final items = await doctor.runDiagnostics(workingDir: tempDir.path);

      final dartCheck = items.firstWhere((e) => e.title == 'Dart SDK');
      expect(dartCheck.passed, isTrue);
      expect(dartCheck.detail, equals('dart 1.0.0'));

      final hurlCheck = items.firstWhere((e) => e.title == 'Hurl CLI');
      expect(hurlCheck.passed, isTrue);
      expect(hurlCheck.isWarning, isTrue);

      final workspaceCheck = items.firstWhere(
        (e) => e.title == 'BSDA Workspace',
      );
      expect(workspaceCheck.passed, isTrue);
      expect(workspaceCheck.isWarning, isTrue);
    });

    test(''
        'Given a BSDA workspace with missing required keys in .env, '
        'When runDiagnostics is called, '
        'Then fails Environment (.env) check listing missing keys'
        '', () async {
      await fileService.writeAsString(
        path: p.join(tempDir.path, CliInfo.bsdaDirName, CliInfo.configFileName),
        content: 'name: delux_pos\n',
      );
      await fileService.writeAsString(
        path: p.join(tempDir.path, '.env'),
        content: 'PORT=8080\n',
      );

      final doctor = DoctorService(
        processService: _SpyProcessService(),
        fileService: fileService,
        envLoaderService: EnvLoaderService(fileService: fileService),
      );

      final items = await doctor.runDiagnostics(workingDir: tempDir.path);

      final envCheck = items.firstWhere((e) => e.title == 'Environment (.env)');
      expect(envCheck.passed, isFalse);
      expect(envCheck.detail, contains('DB_HOST'));
      expect(envCheck.detail, contains('JWT_SECRET'));
    });

    test(''
        'Given a BSDA workspace with complete .env and active PostgreSQL socket, '
        'When runDiagnostics is called, '
        'Then passes all checks including PostgreSQL Connection'
        '', () async {
      final serverSocket = await ServerSocket.bind('127.0.0.1', 0);
      addTearDown(serverSocket.close);

      await fileService.writeAsString(
        path: p.join(tempDir.path, CliInfo.bsdaDirName, CliInfo.configFileName),
        content: 'name: delux_pos\n',
      );
      await fileService.writeAsString(
        path: p.join(tempDir.path, '.env'),
        content:
            '''
PORT=8080
DB_HOST=127.0.0.1
DB_PORT=${serverSocket.port}
DB_NAME=delux_pos_db
DB_USER=root
DB_PASSWORD=secret
JWT_SECRET=abcdef123456
''',
      );

      final doctor = DoctorService(
        processService: _SpyProcessService(),
        fileService: fileService,
        envLoaderService: EnvLoaderService(fileService: fileService),
      );

      final items = await doctor.runDiagnostics(workingDir: tempDir.path);

      expect(items.every((e) => e.passed && !e.isWarning), isTrue);
    });
  });
}
