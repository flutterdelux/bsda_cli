import 'dart:io';

import 'package:{{backend_name}}/src/shared/databases/database_client.dart';
import 'package:{{backend_name}}/src/shared/databases/database_migrator.dart';
import 'package:{{backend_name}}/src/shared/utils/app_logger.dart';
import 'package:logging/logging.dart';

Future<void> main(List<String> args) async {
  AppLogger.init();
  final log = Logger('RemoveMigration');

  if (args.isEmpty || args.first.trim().isEmpty) {
    log.severe('Usage: dart run bin/rm_migrate.dart <migration_path_or_name>');
    exitCode = 64;
    return;
  }

  final dbClient = DatabaseClient();
  await dbClient.initialize();

  try {
    final migrator = DatabaseMigrator(dbClient.pool);
    await migrator.removeMigration(args.first);
  } catch (e, stackTrace) {
    log.severe('Failed to remove migration.', e, stackTrace);
    exitCode = 1;
  } finally {
    await dbClient.pool.close();
  }
}
