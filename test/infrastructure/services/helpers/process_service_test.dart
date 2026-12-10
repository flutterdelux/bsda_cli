import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:test/test.dart';

void main() {
  group('ProcessService', () {
    final processService = ProcessService();

    test(''
        'Given a valid executable and arguments (dart --version), '
        'When run is called, '
        'Then returns ProcessResult with exitCode 0'
        '', () async {
      final result = await processService.run('dart', [
        '--version',
      ], Directory.current.path);

      expect(result.exitCode, equals(0));
      expect(result.stdout.toString(), contains('Dart SDK version'));
    });

    test(''
        'Given a command that exits with non-zero status, '
        'When run is called, '
        'Then throws Exception'
        '', () async {
      expect(
        () => processService.run('dart', [
          '--invalid-flag-that-does-not-exist',
        ], Directory.current.path),
        throwsException,
      );
    });
  });
}
