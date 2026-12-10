import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:test/test.dart';

void main() {
  group('HttpAction', () {
    test(''
        'Given valid lowercase action strings, '
        'When fromString is called, '
        'Then returns the matching HttpAction enum'
        '', () {
      expect(HttpAction.fromString('get'), equals(HttpAction.get));
      expect(HttpAction.fromString('post'), equals(HttpAction.post));
      expect(HttpAction.fromString('put'), equals(HttpAction.put));
      expect(HttpAction.fromString('patch'), equals(HttpAction.patch));
      expect(HttpAction.fromString('delete'), equals(HttpAction.delete));
    });

    test(''
        'Given uppercase or padded action strings, '
        'When fromString is called, '
        'Then trims and parses case-insensitively'
        '', () {
      expect(HttpAction.fromString('  GET  '), equals(HttpAction.get));
      expect(HttpAction.fromString('Post'), equals(HttpAction.post));
      expect(HttpAction.fromString('DELETE'), equals(HttpAction.delete));
    });

    test(''
        'Given an invalid or empty action string, '
        'When fromString is called, '
        'Then throws FormatException'
        '', () {
      expect(() => HttpAction.fromString('options'), throwsFormatException);
      expect(() => HttpAction.fromString('head'), throwsFormatException);
      expect(() => HttpAction.fromString(''), throwsFormatException);
    });
  });
}
