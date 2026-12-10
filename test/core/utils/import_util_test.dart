import 'package:bsda_cli/core/utils/import_util.dart';
import 'package:test/test.dart';

void main() {
  group('ImportUtil', () {
    test(''
        'Given unsorted dart:, package:, and relative imports with duplicates, '
        'When sort is called, '
        'Then deduplicates and orders by dart:, package:, then relative alphabetically'
        '', () {
      const rawImports = [
        "import '../models/note.dart';",
        "import 'package:shelf/shelf.dart';",
        "import 'dart:io';",
        "import 'package:args/args.dart';",
        "import 'dart:convert';",
        "import 'dart:io';",
        "import './helper.dart';",
      ];

      final result = ImportUtil.sort(rawImports);

      expect(
        result.toList(),
        equals([
          "import 'dart:convert';",
          "import 'dart:io';",
          "import 'package:args/args.dart';",
          "import 'package:shelf/shelf.dart';",
          "import '../models/note.dart';",
          "import './helper.dart';",
        ]),
      );
    });

    test(''
        'Given an empty iterable of imports, '
        'When sort is called, '
        'Then returns an empty set'
        '', () {
      final result = ImportUtil.sort(const []);

      expect(result, isEmpty);
    });
  });
}
