import 'package:{{backend_name}}/src/shared/validators/validator_regex.dart';
import 'package:test/test.dart';

void main() {
  group('ValidatorRegex', () {
    test(''
        'Given blank or control-character strings, '
        'When blankRegex is tested, '
        'Then matches blank strings and rejects non-blank strings'
        '', () {
      expect(ValidatorRegex.blankRegex.hasMatch(''), isTrue);
      expect(ValidatorRegex.blankRegex.hasMatch('   \t\n '), isTrue);
      expect(ValidatorRegex.blankRegex.hasMatch('hello'), isFalse);
    });

    test(''
        'Given valid and invalid email addresses, '
        'When emailRegex is tested, '
        'Then matches valid emails and rejects malformed ones'
        '', () {
      expect(ValidatorRegex.emailRegex.hasMatch('user@example.com'), isTrue);
      expect(ValidatorRegex.emailRegex.hasMatch('invalid-email'), isFalse);
      expect(ValidatorRegex.emailRegex.hasMatch('user@'), isFalse);
    });

    test(''
        'Given valid and invalid UUID v4 strings, '
        'When uuidV4Regex is tested, '
        'Then matches valid UUID v4 and rejects invalid formats'
        '', () {
      expect(
        ValidatorRegex.uuidV4Regex.hasMatch(
          '550e8400-e29b-41d4-a716-446655440000',
        ),
        isTrue,
      );
      expect(ValidatorRegex.uuidV4Regex.hasMatch('not-a-uuid'), isFalse);
    });
  });
}
