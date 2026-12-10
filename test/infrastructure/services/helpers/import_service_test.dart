import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/import_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('ImportService', () {
    late Directory tempDir;
    final fileService = FileService();
    final importService = ImportService(fileService: fileService);

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('import_service_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a non-existent target file path, '
        'When injectImport is called with non-empty imports, '
        'Then throws Exception'
        '', () async {
      final missingPath = p.join(tempDir.path, 'missing.dart');

      expect(
        () => importService.injectImport(
          path: missingPath,
          imports: {"import 'dart:io';"},
        ),
        throwsException,
      );
    });

    test(''
        'Given a Dart file without existing imports, '
        'When injectImport is called, '
        'Then prepends sorted imports at the top of the file'
        '', () async {
      final filePath = p.join(tempDir.path, 'no_imports.dart');
      await fileService.writeAsString(
        path: filePath,
        content: 'class Empty {}\n',
      );

      await importService.injectImport(
        path: filePath,
        imports: {"import '../models/note.dart';", "import 'dart:io';"},
      );

      final updated = await fileService.readAsString(filePath);
      expect(
        updated,
        equals(
          "import 'dart:io';\n"
          "import '../models/note.dart';\n\n"
          'class Empty {}\n',
        ),
      );
    });

    test(''
        'Given a Dart file with existing imports, '
        'When injectImport is called with new and duplicate imports, '
        'Then merges, deduplicates, and sorts all imports in place'
        '', () async {
      final filePath = p.join(tempDir.path, 'existing_imports.dart');
      await fileService.writeAsString(
        path: filePath,
        content: '''
import 'package:shelf/shelf.dart';

class NoteHandler {}
''',
      );

      await importService.injectImport(
        path: filePath,
        imports: {
          "import 'package:shelf/shelf.dart';",
          "import 'dart:convert';",
          "import '../services/note_service.dart';",
        },
      );

      final updated = await fileService.readAsString(filePath);
      expect(
        updated,
        contains(
          "import 'dart:convert';\n"
          "import 'package:shelf/shelf.dart';\n"
          "import '../services/note_service.dart';",
        ),
      );
    });
  });
}
