import 'package:postgres/postgres.dart';

abstract final class DatabaseErrorHelper {
  static bool isUniqueConstraintViolation(PgException error) {
    final message = error.message.toLowerCase();
    return message.contains('unique constraint') ||
        message.contains('duplicate key');
  }
}
