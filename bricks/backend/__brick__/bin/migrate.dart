import 'dart:io';

import 'package:{{backend_name}}/src/shared/databases/database_client.dart';
import 'package:{{backend_name}}/src/shared/databases/database_migrator.dart';
import 'package:{{backend_name}}/src/shared/utils/app_logger.dart';
import 'package:logging/logging.dart';

Future<void> main() async {
  AppLogger.init();
  final log = Logger('Migration');

  final dbClient = DatabaseClient();
  await dbClient.initialize();
  log.info('Connected to PostgreSQL pool successfully!');

  try {
    final migrator = DatabaseMigrator(dbClient.pool);
    await migrator.migrate();
  } catch (e, stackTrace) {
    log.severe('Migration failed.', e, stackTrace);
    exitCode = 1;
  } finally {
    await dbClient.pool.close();
  }
}
