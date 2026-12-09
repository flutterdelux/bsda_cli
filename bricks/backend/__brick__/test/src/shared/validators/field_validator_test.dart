import 'package:{{backend_name}}/src/shared/validators/field_validator.dart';
import 'package:{{backend_name}}/src/shared/validators/validation_rule.dart';
import 'package:{{backend_name}}/src/shared/validators/validator_regex.dart';
import 'package:test/test.dart';

void main() {
  group('FieldValidator', () {
    test(''
        'Given a payload missing a required field, '
        'When validate is called, '
        'Then returns missing required field error'
        '', () {
      final errors = FieldValidator.validate(
        payload: {},
        rules: const [ValidationRule(field: 'title', type: String)],
      );

      expect(errors, equals(['Missing required field: title']));
    });

    test(''
        'Given a payload missing an optional field, '
        'When validate is called, '
        'Then returns no errors'
        '', () {
      final errors = FieldValidator.validate(
        payload: {},
        rules: const [
          ValidationRule(field: 'notes', type: String, isRequired: false),
        ],
      );

      expect(errors, isEmpty);
    });

    test(''
        'Given a null value for a non-nullable field, '
        'When validate is called, '
        'Then returns cannot be null error'
        '', () {
      final errors = FieldValidator.validate(
        payload: {'title': null},
        rules: const [ValidationRule(field: 'title', type: String)],
      );

      expect(errors, equals(['Field title cannot be null']));
    });

    test(''
        'Given a null value for a nullable field, '
        'When validate is called, '
        'Then returns no errors'
        '', () {
      final errors = FieldValidator.validate(
        payload: {'subtitle': null},
        rules: const [
          ValidationRule(field: 'subtitle', type: String, isNullable: true),
        ],
      );

      expect(errors, isEmpty);
    });

    test(''
        'Given a value with mismatched runtime type, '
        'When validate is called, '
        'Then returns type mismatch error'
        '', () {
      final errors = FieldValidator.validate(
        payload: {'age': '25'},
        rules: const [ValidationRule(field: 'age', type: int)],
      );

      expect(errors, equals(['Field age must be of type int']));
    });

    test(''
        'Given a numeric value outside minValue and maxValue bounds, '
        'When validate is called, '
        'Then returns numeric bound errors'
        '', () {
      final errors = FieldValidator.validate(
        payload: {'quantity': 0, 'discount': 150},
        rules: const [
          ValidationRule(field: 'quantity', type: int, minValue: 1),
          ValidationRule(field: 'discount', type: int, maxValue: 100),
        ],
      );

      expect(
        errors,
        equals([
          'Field quantity must be greater than or equal to 1.',
          'Field discount must be less than or equal to 100.',
        ]),
      );
    });

    test(''
        'Given a blank whitespace-only string, '
        'When validate is called, '
        'Then returns cannot be empty error'
        '', () {
      final errors = FieldValidator.validate(
        payload: {'title': '   '},
        rules: const [ValidationRule(field: 'title', type: String)],
      );

      expect(errors, equals(['Field title cannot be empty']));
    });

    test(''
        'Given a string violating minLength, maxLength, or pattern, '
        'When validate is called, '
        'Then returns length and pattern format errors'
        '', () {
      final errors = FieldValidator.validate(
        payload: {'username': 'ab', 'email': 'invalid-email'},
        rules: [
          const ValidationRule(
            field: 'username',
            type: String,
            minLength: 3,
            maxLength: 10,
          ),
          ValidationRule(
            field: 'email',
            type: String,
            pattern: ValidatorRegex.emailRegex,
          ),
        ],
      );

      expect(
        errors,
        equals([
          'Field username must be at least 3 characters long.',
          'Field email does not match the required pattern format.',
        ]),
      );
    });

    test(''
        'Given a valid payload matching all rules, '
        'When validate is called, '
        'Then returns empty error list'
        '', () {
      final errors = FieldValidator.validate(
        payload: {
          'email': 'cashier@deluxpos.com',
          'price': 25000.0,
          'active': true,
        },
        rules: [
          ValidationRule(
            field: 'email',
            type: String,
            pattern: ValidatorRegex.emailRegex,
          ),
          const ValidationRule(field: 'price', type: double, minValue: 0),
          const ValidationRule(field: 'active', type: bool),
        ],
      );

      expect(errors, isEmpty);
    });
  });
}
