// test/infrastructure/services/run_service_test.dart
import 'dart:io';

import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/run_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _SpyProcessService extends ProcessService {
  List<String>? arguments;

  @override
  Future<void> runStream(
    String executable,
    List<String> arguments,
    String workingDirPath, {
    Map<String, String>? environment,
  }) async {
    this.arguments = arguments;
  }
}

void main() {
  group('RunService', () {
    late Directory tempDir;
    late _SpyProcessService spyProcess;
    late RunService runService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('run_service_test_');
      spyProcess = _SpyProcessService();
      runService = RunService(
        processService: spyProcess,
        fileService: fileService,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given missing .bsda/run.sh script, '
        'When runScript is called, '
        'Then throws Exception'
        '', () async {
      final backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
      );

      expect(() => runService.runScript(backend), throwsException);
    });

    test(''
        'Given existing .bsda/run.sh script, '
        'When runScript is called, '
        'Then executes bash with relative path .bsda/run.sh'
        '', () async {
      await fileService.writeAsString(
        path: p.join(tempDir.path, '.bsda', 'run.sh'),
        content: '#!/bin/bash\n',
      );
      final backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
      );

      await runService.runScript(backend);

      expect(spyProcess.arguments, equals([p.join('.bsda', 'run.sh')]));
    });
  });
}
