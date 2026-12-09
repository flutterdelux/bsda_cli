import 'package:{{backend_name}}/src/shared/enums/user_role.dart';
import 'package:test/test.dart';

void main() {
  group('UserRole', () {
    test(''
        'Given a valid uppercase role string, '
        'When tryParse is called, '
        'Then returns the matching UserRole'
        '', () {
      final expectedRole = UserRole.values.first;

      final result = UserRole.tryParse(expectedRole.value);

      expect(result, equals(expectedRole));
    });

    test(''
        'Given a valid lowercase role string, '
        'When tryParse is called, '
        'Then parses case-insensitively and returns the matching UserRole'
        '', () {
      final expectedRole = UserRole.values.first;

      final result = UserRole.tryParse(expectedRole.value.toLowerCase());

      expect(result, equals(expectedRole));
    });

    test(''
        'Given an unknown role string, '
        'When tryParse is called, '
        'Then returns null'
        '', () {
      final result = UserRole.tryParse('NON_EXISTENT_ROLE');

      expect(result, isNull);
    });

    test(''
        'Given an empty string, '
        'When tryParse is called, '
        'Then returns null'
        '', () {
      final result = UserRole.tryParse('');

      expect(result, isNull);
    });

{{{role_getter_tests}}}
  });
}
