import 'dart:io';

abstract class EnvHelper {
  static final _env = Platform.environment;

  static final isProd = _env['IS_PROD'] == 'true';

  // Server
  static final host = _env['HOST'] ?? '0.0.0.0';
  static final port = int.tryParse(_env['PORT'].toString()) ?? 8080;
  static final storageBaseUrl =
      _env['STORAGE_BASE_URL'] ?? 'http://localhost:$port';

  // Database
  static final dbHost = _env['DB_HOST'] ?? 'localhost';
  static final dbPort = int.tryParse(_env['DB_PORT'].toString()) ?? 5432;
  static final dbName = _env['DB_NAME'] ?? 'delux_db';
  static final dbUsername = _env['DB_USER'] ?? 'root';
  static final dbPassword = _env['DB_PASSWORD'] ?? 'rootpassword';

  // Authentication
  static final jwtSecret = _env['JWT_SECRET'] ?? 'abcdef';
}
