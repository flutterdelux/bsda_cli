import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:test/test.dart';

void main() {
  group('HttpAction', () {
    test(''
        'Given valid lowercase action strings, '
        'When fromString is called, '
        'Then returns the matching HttpAction enum'
        '', () {
      expect(HttpAction.tryParse('get'), equals(HttpAction.get));
      expect(HttpAction.tryParse('post'), equals(HttpAction.post));
      expect(HttpAction.tryParse('put'), equals(HttpAction.put));
      expect(HttpAction.tryParse('patch'), equals(HttpAction.patch));
      expect(HttpAction.tryParse('delete'), equals(HttpAction.delete));
    });

    test(''
        'Given uppercase or padded action strings, '
        'When fromString is called, '
        'Then trims and parses case-insensitively'
        '', () {
      expect(HttpAction.tryParse('  GET  '), equals(HttpAction.get));
      expect(HttpAction.tryParse('Post'), equals(HttpAction.post));
      expect(HttpAction.tryParse('DELETE'), equals(HttpAction.delete));
    });

    test(''
        'Given an invalid or empty action string, '
        'When fromString is called, '
        'Then return null'
        '', () {
      expect(HttpAction.tryParse('options'), null);
      expect(HttpAction.tryParse('head'), null);
      expect(HttpAction.tryParse(''), null);
    });
  });
}
