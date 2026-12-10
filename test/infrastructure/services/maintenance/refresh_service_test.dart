import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/refresh_service.dart';
import 'package:test/test.dart';

class _SpyProcessService extends ProcessService {
  String? executable;
  List<String>? arguments;
  String? workingDirPath;
  bool shouldThrow = false;

  @override
  Future<ProcessResult> run(
    String executable,
    List<String> arguments,
    String workingDirPath,
  ) async {
    this.executable = executable;
    this.arguments = arguments;
    this.workingDirPath = workingDirPath;

    if (shouldThrow) {
      throw Exception('pub get failed');
    }

    return ProcessResult(0, 0, '', '');
  }
}

void main() {
  group('RefreshService', () {
    late _SpyProcessService spyProcess;
    late RefreshService service;

    setUp(() {
      spyProcess = _SpyProcessService();
      service = RefreshService(processService: spyProcess);
    });

    test(''
        'Given a target workspace path, '
        'When refresh is called, '
        'Then reports progress and executes dart pub get'
        '', () async {
      final messages = <String>[];

      await service.refresh('/tmp/delux_pos', onProgress: messages.add);

      expect(messages, equals(['Running dart pub get at /tmp/delux_pos']));
      expect(spyProcess.executable, equals('dart'));
      expect(spyProcess.arguments, equals(['pub', 'get']));
      expect(spyProcess.workingDirPath, equals('/tmp/delux_pos'));
    });

    test(''
        'Given ProcessService throws an exception, '
        'When refresh is called, '
        'Then propagates the exception'
        '', () async {
      spyProcess.shouldThrow = true;

      expect(
        () => service.refresh('/tmp/delux_pos', onProgress: (_) {}),
        throwsException,
      );
    });
  });
}
