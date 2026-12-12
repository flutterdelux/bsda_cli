import 'dart:io';

import 'package:{{backend_name}}/src/shared/databases/database_client.dart';
import 'package:{{backend_name}}/src/shared/databases/database_seeder.dart';
import 'package:{{backend_name}}/src/shared/utils/app_logger.dart';
import 'package:logging/logging.dart';

Future<void> main() async {
  AppLogger.init();
  final log = Logger('Seed');

  final dbClient = DatabaseClient();
  await dbClient.initialize();
  log.info('Connected to PostgreSQL pool successfully!');

  try {
    final seeder = DatabaseSeeder(dbClient.pool);
    await seeder.seed();
  } catch (e, stackTrace) {
    log.severe('Seeding failed.', e, stackTrace);
    exitCode = 1;
  } finally {
    await dbClient.pool.close();
  }
}
