import 'package:{{backend_name}}/src/shared/validators/request_validator.dart';
import 'package:test/test.dart';

void main() {
  group('RequestValidator', () {
    group('checkAllowedKeys', () {
      test(''
          'Given payload containing only allowed keys, '
          'When checkAllowedKeys is called, '
          'Then returns empty list'
          '', () {
        final errors = RequestValidator.checkAllowedKeys(
          payload: {'title': 'Note', 'content': 'Body'},
          allowedKeys: {'title', 'content'},
        );

        expect(errors, isEmpty);
      });

      test(''
          'Given payload containing unexpected keys, '
          'When checkAllowedKeys is called, '
          'Then returns error for each disallowed key'
          '', () {
        final errors = RequestValidator.checkAllowedKeys(
          payload: {'title': 'Note', 'is_admin': true},
          allowedKeys: {'title', 'content'},
        );

        expect(errors, equals(['Key is_admin is not allowed.']));
      });
    });

    group('parseBody', () {
      test(''
          'Given a valid JSON object string, '
          'When parseBody is called, '
          'Then returns decoded map and null error'
          '', () {
        final result = RequestValidator.parseBody('{"title":"Note 1"}');

        expect(result.error, isNull);
        expect(result.payload, equals({'title': 'Note 1'}));
      });

      test(''
          'Given a valid JSON array instead of an object, '
          'When parseBody is called, '
          'Then returns JSON object error'
          '', () {
        final result = RequestValidator.parseBody('[1, 2, 3]');

        expect(result.payload, isNull);
        expect(result.error, equals('Payload must be a valid JSON object'));
      });

      test(''
          'Given malformed JSON or empty body, '
          'When parseBody is called, '
          'Then returns malformed JSON error'
          '', () {
        final result = RequestValidator.parseBody('');

        expect(result.payload, isNull);
        expect(result.error, equals('Malformed JSON payload or empty body'));
      });
    });
  });
}
