// test/infrastructure/services/serve_service_test.dart
import 'dart:io';

import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/serve_service.dart';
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
  group('ServeService', () {
    late Directory tempDir;
    late _SpyProcessService spyProcess;
    late ServeService serveService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('serve_service_test_');
      spyProcess = _SpyProcessService();
      serveService = ServeService(
        envLoaderService: EnvLoaderService(fileService: fileService),
        processService: spyProcess,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a BackendParam and .env file, '
        'When serve is called, '
        'Then runs dart run bin/server.dart with loaded environment variables'
        '', () async {
      await fileService.writeAsString(
        path: p.join(tempDir.path, '.env'),
        content: 'PORT=4040\n',
      );
      final backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
      );

      await serveService.serve(backend: backend, onProgress: (_) {});

      expect(spyProcess.executable, equals('dart'));
      expect(
        spyProcess.arguments,
        equals(['run', p.join('bin', 'server.dart')]),
      );
      expect(spyProcess.environment?['PORT'], equals('4040'));
    });
  });
}
