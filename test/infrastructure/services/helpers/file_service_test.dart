import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('FileService', () {
    final service = FileService();
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('file_service_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a file path inside non-existent parent folders, '
        'When writeAsString, readAsString, readAsLines, and delete are called, '
        'Then creates parent folders, reads content, and deletes file'
        '', () async {
      final targetPath = p.join(tempDir.path, 'nested', 'sample.txt');

      expect(service.existsSync(targetPath), isFalse);
      expect(await service.exists(targetPath), isFalse);

      await service.writeAsString(path: targetPath, content: 'line1\nline2');

      expect(service.existsSync(targetPath), isTrue);
      expect(await service.readAsString(targetPath), equals('line1\nline2'));
      expect(await service.readAsLines(targetPath), equals(['line1', 'line2']));

      await service.delete(targetPath);
      expect(await service.exists(targetPath), isFalse);
    });

    test(''
        'Given binary bytes, '
        'When writeAsBytes is called, '
        'Then writes exact bytes to disk'
        '', () async {
      final targetPath = p.join(tempDir.path, 'data.bin');

      await service.writeAsBytes(path: targetPath, bytes: [1, 2, 3, 4]);

      expect(await File(targetPath).readAsBytes(), equals([1, 2, 3, 4]));
    });
  });
}
