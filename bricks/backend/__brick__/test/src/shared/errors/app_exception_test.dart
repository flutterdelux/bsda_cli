import 'package:{{backend_name}}/src/shared/errors/app_exception.dart';
import 'package:test/test.dart';

void main() {
  group('AppException', () {
    group('NotFoundException', () {
      test(''
          'Given a resource name, '
          'When NotFoundException is instantiated, '
          'Then sets RESOURCE_NOT_FOUND code and formatted message'
          '', () {
        const exception = NotFoundException(resource: 'Note');

        expect(exception, isA<AppException>());
        expect(exception.resource, equals('Note'));
        expect(exception.code, equals('RESOURCE_NOT_FOUND'));
        expect(exception.message, equals('Note not found.'));
        expect(
          exception.toString(),
          equals('RESOURCE_NOT_FOUND: Note not found.'),
        );
      });
    });

    group('ConflictException', () {
      test(''
          'Given no custom arguments, '
          'When ConflictException is instantiated, '
          'Then uses default CONFLICT code, message, and empty errors list'
          '', () {
        const exception = ConflictException();

        expect(exception, isA<AppException>());
        expect(exception.code, equals('CONFLICT'));
        expect(exception.message, equals('Resource conflict.'));
        expect(exception.errors, isEmpty);
        expect(exception.toString(), equals('CONFLICT: Resource conflict.'));
      });

      test(''
          'Given a custom message and errors list, '
          'When ConflictException is instantiated, '
          'Then stores the custom message and errors list'
          '', () {
        const exception = ConflictException(
          message: 'Email already registered.',
          errors: ['email must be unique'],
        );

        expect(exception.code, equals('CONFLICT'));
        expect(exception.message, equals('Email already registered.'));
        expect(exception.errors, equals(['email must be unique']));
        expect(
          exception.toString(),
          equals('CONFLICT: Email already registered.'),
        );
      });
    });
  });
}
