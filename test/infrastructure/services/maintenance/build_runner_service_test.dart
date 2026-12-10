import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/build_runner_service.dart';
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
      throw Exception('build_runner failed');
    }

    return ProcessResult(0, 0, '', '');
  }
}

void main() {
  group('BuildRunnerService', () {
    late _SpyProcessService spyProcess;
    late BuildRunnerService service;

    setUp(() {
      spyProcess = _SpyProcessService();
      service = BuildRunnerService(processService: spyProcess);
    });

    test(''
        'Given a target workspace path, '
        'When runBuildRunner is called, '
        'Then reports progress and executes dart run build_runner build --delete-conflicting-outputs'
        '', () async {
      final messages = <String>[];

      await service.runBuildRunner('/tmp/delux_pos', onProgress: messages.add);

      expect(messages, equals(['Running build_runner at /tmp/delux_pos']));
      expect(spyProcess.executable, equals('dart'));
      expect(
        spyProcess.arguments,
        equals([
          'run',
          'build_runner',
          'build',
          '--delete-conflicting-outputs',
        ]),
      );
      expect(spyProcess.workingDirPath, equals('/tmp/delux_pos'));
    });

    test(''
        'Given ProcessService throws an exception, '
        'When runBuildRunner is called, '
        'Then propagates the exception'
        '', () async {
      spyProcess.shouldThrow = true;

      expect(
        () => service.runBuildRunner('/tmp/delux_pos', onProgress: (_) {}),
        throwsException,
      );
    });
  });
}
