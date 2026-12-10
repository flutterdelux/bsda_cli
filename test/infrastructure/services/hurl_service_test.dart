import 'dart:io';

import 'package:bsda_cli/domain/params/hurl_param.dart';
import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/hurl_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _SpyProcessService extends ProcessService {
  bool hurlInstalled = true;
  List<String>? streamArgs;

  @override
  Future<ProcessResult> run(
    String executable,
    List<String> arguments,
    String workingDirPath,
  ) async {
    if (executable == 'hurl' && !hurlInstalled) {
      throw Exception('hurl not found');
    }
    return ProcessResult(0, 0, 'hurl 8.0.1', '');
  }

  @override
  Future<void> runStream(
    String executable,
    List<String> arguments,
    String workingDirPath, {
    Map<String, String>? environment,
  }) async {
    streamArgs = arguments;
  }
}

void main() {
  group('HurlService', () {
    late Directory tempDir;
    late _SpyProcessService spyProcess;
    late HurlService hurlService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hurl_service_test_');
      spyProcess = _SpyProcessService();
      hurlService = HurlService(
        envLoaderService: EnvLoaderService(fileService: fileService),
        processService: spyProcess,
        directoryService: DirectoryService(),
        fileService: fileService,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given hurl CLI is not installed, '
        'When run is called, '
        'Then throws StateError instructing user to install Hurl'
        '', () async {
      spyProcess.hurlInstalled = false;
      final hurl = HurlParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
      );

      expect(
        () => hurlService.run(hurl: hurl, onProgress: (_) {}),
        throwsStateError,
      );
    });

    test(''
        'Given .env with HOST=0.0.0.0, PORT=9090, existing note.hurl, and isDetail true, '
        'When run is called, '
        'Then maps 0.0.0.0 to localhost and passes --verbose and --variable host=http://localhost:9090'
        '', () async {
      await fileService.writeAsString(
        path: p.join(tempDir.path, '.env'),
        content: 'HOST=0.0.0.0\nPORT=9090\n',
      );
      final targetFile = p.join(
        tempDir.path,
        'test',
        'hurl',
        'v1',
        'note.hurl',
      );
      await fileService.writeAsString(
        path: targetFile,
        content: 'GET {{host}}/health',
      );

      final hurl = HurlParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        versionName: 'v1',
        featureName: 'note',
        isDetail: true,
      );

      await hurlService.run(hurl: hurl, onProgress: (_) {});

      expect(
        spyProcess.streamArgs,
        equals([
          '--test',
          '--verbose',
          '--variable',
          'host=http://localhost:9090',
          targetFile,
        ]),
      );
    });
  });
}
