import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/fix_import_service.dart';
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
      throw Exception('Process failed');
    }

    return ProcessResult(0, 0, '', '');
  }
}

void main() {
  group('FixImportService', () {
    late _SpyProcessService spyProcess;
    late FixImportService service;

    setUp(() {
      spyProcess = _SpyProcessService();
      service = FixImportService(processService: spyProcess);
    });

    test(''
        'Given a target workspace path, '
        'When fixImport is called, '
        'Then reports progress and runs dart fix for directives_ordering and unused_import'
        '', () async {
      final messages = <String>[];

      await service.fixImport('/tmp/delux_pos', onProgress: messages.add);

      expect(messages, equals(['Fixing imports at /tmp/delux_pos...']));
      expect(spyProcess.executable, equals('dart'));
      expect(
        spyProcess.arguments,
        equals([
          'fix',
          '--apply',
          '--code=directives_ordering',
          '--code=unused_import',
        ]),
      );
      expect(spyProcess.workingDirPath, equals('/tmp/delux_pos'));
    });

    test(''
        'Given ProcessService throws an exception, '
        'When fixImport is called, '
        'Then propagates the exception'
        '', () async {
      spyProcess.shouldThrow = true;

      expect(
        () => service.fixImport('/tmp/delux_pos', onProgress: (_) {}),
        throwsException,
      );
    });
  });
}
