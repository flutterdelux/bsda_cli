import 'package:postgres/postgres.dart';

abstract final class DatabaseErrorHelper {
  static bool isUniqueConstraintViolation(ServerException error) {
    final message = error.message.toLowerCase();
    return message.contains('unique constraint') ||
        message.contains('duplicate key');
  }
}
