import 'dart:io';

import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/infrastructure/services/backend_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/mason_generator_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/build_runner_service.dart';
import 'package:mason/mason.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _SpyProcessService extends ProcessService {
  final List<(String exe, List<String> args, String dir)> calls = [];

  @override
  Future<ProcessResult> run(
    String executable,
    List<String> arguments,
    String workingDirPath,
  ) async {
    calls.add((executable, arguments, workingDirPath));
    // Simulasikan folder test bawaan server-shelf agar _directoryService.delete berhasil
    if (arguments.length >= 2 && arguments[0] == 'create') {
      final projectDir = Directory(
        p.join(workingDirPath, arguments.last, 'test'),
      );
      await projectDir.create(recursive: true);
    }
    return ProcessResult(0, 0, '', '');
  }
}

class _SpyMasonGeneratorService extends MasonGeneratorService {
  Map<String, dynamic>? capturedVars;
  String? capturedTargetPath;

  _SpyMasonGeneratorService({
    required super.directoryService,
    required super.reportService,
  });

  @override
  Future<void> generate({
    required MasonBundle bundle,
    required String targetPath,
    required Map<String, dynamic> vars,
  }) async {
    capturedTargetPath = targetPath;
    capturedVars = vars;
  }
}

void main() {
  group('BackendService', () {
    late Directory tempDir;
    late _SpyProcessService spyProcess;
    late _SpyMasonGeneratorService spyGenerator;
    late BackendService backendService;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('backend_service_test_');
      final dirService = DirectoryService();
      final fileService = FileService();
      final reportService = OperationReportService(
        directoryService: dirService,
      );
      spyProcess = _SpyProcessService();
      spyGenerator = _SpyMasonGeneratorService(
        directoryService: dirService,
        reportService: reportService,
      );
      backendService = BackendService(
        processService: spyProcess,
        reportService: reportService,
        directoryService: dirService,
        fileService: fileService,
        generatorService: spyGenerator,
        buildRunnerService: BuildRunnerService(processService: spyProcess),
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given BackendParam with custom roles, withExample true, and withDrb true, '
        'When generate is called, '
        'Then creates .bsda config, run.sh example, passes 64-char hex jwt_secret and role vars to Mason, and runs build_runner'
        '', () async {
      final backendPath = p.join(tempDir.path, 'delux_pos');
      const backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: '', // diisi dinamis di bawah
      );
      final targetBackend = BackendParam(
        backendName: backend.backendName,
        backendPath: backendPath,
        roles: const ['admin', 'cashier'],
        withExample: true,
        withDrb: true,
      );

      await backendService.generate(backend: targetBackend, onProgress: (_) {});

      expect(
        await File(p.join(backendPath, '.bsda', 'config.yaml')).exists(),
        isTrue,
      );
      final runContent = await File(
        p.join(backendPath, '.bsda', 'run.sh'),
      ).readAsString();
      expect(runContent, contains('bsda gen'));

      expect(spyGenerator.capturedTargetPath, equals(backendPath));
      expect(spyGenerator.capturedVars?['backend_name'], equals('delux_pos'));
      expect(
        spyGenerator.capturedVars?['role_entries'],
        contains("admin('ADMIN')"),
      );
      expect(
        spyGenerator.capturedVars?['role_getters'],
        contains('bool get isCashier'),
      );
      expect(
        spyGenerator.capturedVars?['role_getter_tests'],
        contains('Given UserRole.admin'),
      );

      final jwtSecret = spyGenerator.capturedVars?['jwt_secret'] as String;
      expect(jwtSecret, matches(RegExp(r'^[0-9a-f]{64}$')));

      // Pastikan build_runner dipanggil karena withDrb: true
      expect(
        spyProcess.calls.any((c) => c.$2.contains('build_runner')),
        isTrue,
      );
    });
  });
}
