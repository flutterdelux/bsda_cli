import 'dart:io';

import 'package:{{backend_name}}/src/shared/utils/assets_helper.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('AssetsHelper', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('assets_helper_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a valid JSON list file, '
        'When loadList is called, '
        'Then returns parsed list of maps'
        '', () async {
      final file = File(p.join(tempDir.path, 'items.json'));
      await file.writeAsString('[{"id": 1, "name": "Item A"}]');

      final result = AssetsHelper.loadList(path: file.path);

      expect(
        result,
        equals([
          {'id': 1, 'name': 'Item A'},
        ]),
      );
    });

    test(''
        'Given a non-existent file path, '
        'When loadList is called, '
        'Then returns an empty list'
        '', () {
      final missingPath = p.join(tempDir.path, 'missing.json');

      final result = AssetsHelper.loadList(path: missingPath);

      expect(result, isEmpty);
    });

    test(''
        'Given a JSON file whose root is an object instead of a list, '
        'When loadList is called, '
        'Then returns an empty list'
        '', () async {
      final file = File(p.join(tempDir.path, 'object.json'));
      await file.writeAsString('{"id": 1}');

      final result = AssetsHelper.loadList(path: file.path);

      expect(result, isEmpty);
    });

    test(''
        'Given a malformed JSON file, '
        'When loadList is called, '
        'Then catches error and returns an empty list'
        '', () async {
      final file = File(p.join(tempDir.path, 'broken.json'));
      await file.writeAsString('{invalid json');

      final result = AssetsHelper.loadList(path: file.path);

      expect(result, isEmpty);
    });
  });
}
