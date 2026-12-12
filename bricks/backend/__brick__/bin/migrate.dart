import 'dart:io';

import 'package:{{backend_name}}/src/shared/utils/app_logger.dart';
import 'package:{{backend_name}}/src/shared/databases/database_client.dart';
import 'package:{{backend_name}}/src/shared/databases/database_migrator.dart';
import 'package:{{backend_name}}/src/shared/databases/database_seeder.dart';
import 'package:{{backend_name}}/src/shared/utils/env_helper.dart';
import 'package:logging/logging.dart';

Future<void> main(List<String> args) async {
  AppLogger.init();
  final log = Logger('Migration');

  final fresh = args.contains('--fresh');
  final seed = args.contains('--seed');
  final force = args.contains('--force');
  if (force && !fresh) {
    log.severe('--force can only be used together with --fresh.');
    exitCode = 64;
    return;
  }
  if (fresh && EnvHelper.isProd && !force) {
    log.severe(
      'Refusing destructive --fresh in production. Pass --force only if this reset is intentional.',
    );
    exitCode = 64;
    return;
  }

  final dbClient = DatabaseClient();
  await dbClient.initialize();
  log.info('Connected to PostgreSQL pool successfully!');

  try {
    final migrator = DatabaseMigrator(dbClient.pool);
    if (fresh) await migrator.fresh();
    await migrator.migrate();
    if (seed) {
      await DatabaseSeeder(dbClient.pool).seed();
    }
  } catch (e, stackTrace) {
    log.severe('Migration failed.', e, stackTrace);
    exitCode = 1;
  } finally {
    await dbClient.pool.close();
  }
}
