import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('DirectoryService', () {
    final service = DirectoryService();
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('dir_service_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a nested directory path, '
        'When create, exists, and delete are called, '
        'Then creates and removes the directory accurately'
        '', () async {
      final nestedPath = p.join(tempDir.path, 'v1', 'note');

      expect(await service.exists(nestedPath), isFalse);

      await service.create(nestedPath);
      expect(await service.exists(nestedPath), isTrue);

      await service.delete(nestedPath);
      expect(await service.exists(nestedPath), isFalse);
    });

    test(''
        'Given a directory containing files and subdirectories, '
        'When listPaths is called with a file filter, '
        'Then returns only matching paths'
        '', () async {
      final fileAPath = p.join(tempDir.path, 'a.sql');
      final fileBPath = p.join(tempDir.path, 'b.txt');
      final subDirPath = p.join(tempDir.path, 'sub');

      await File(fileAPath).writeAsString('SELECT 1;');
      await File(fileBPath).writeAsString('hello');
      await Directory(subDirPath).create();

      final sqlPaths = await service.listPaths(
        dirPath: tempDir.path,
        where: (entity, isFile) => isFile && entity.path.endsWith('.sql'),
      );

      expect(sqlPaths, equals([fileAPath]));
    });
  });
}
