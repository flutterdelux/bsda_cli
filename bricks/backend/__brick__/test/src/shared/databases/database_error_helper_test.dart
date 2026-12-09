import 'package:{{backend_name}}/src/shared/databases/database_error_helper.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

void main() {
  group('DatabaseErrorHelper', () {
    test(''
        'Given a ServerException containing "unique constraint", '
        'When isUniqueConstraintViolation is called, '
        'Then returns true'
        '', () {
      final error = PgException(
        'ERROR: duplicate key value violates unique constraint "notes_title_key"',
      );

      final result = DatabaseErrorHelper.isUniqueConstraintViolation(error);

      expect(result, isTrue);
    });

    test(''
        'Given a ServerException containing "duplicate key" in uppercase, '
        'When isUniqueConstraintViolation is called, '
        'Then returns true'
        '', () {
      final error = PgException(
        'ERROR: DUPLICATE KEY violates index "users_email_idx"',
      );

      final result = DatabaseErrorHelper.isUniqueConstraintViolation(error);

      expect(result, isTrue);
    });

    test(''
        'Given a ServerException for a foreign key or syntax error, '
        'When isUniqueConstraintViolation is called, '
        'Then returns false'
        '', () {
      final error = PgException(
        'ERROR: insert or update on table "notes" violates foreign key constraint',
      );

      final result = DatabaseErrorHelper.isUniqueConstraintViolation(error);

      expect(result, isFalse);
    });
  });
}
