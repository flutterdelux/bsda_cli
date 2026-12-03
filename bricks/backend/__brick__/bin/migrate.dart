import 'dart:io';

import 'package:{{backend_name}}/src/shared/databases/database_migrator.dart';
import 'package:{{backend_name}}/src/shared/utils/database_service.dart';

Future<void> main() async {
  final dbService = DatabaseService();
  await dbService.initialize();

  try {
    final migrator = DatabaseMigrator(dbService.pool);
    await migrator.migrate();
  } catch (e) {
    stderr.writeln('[Migration] Error: $e');
    exitCode = 1;
  } finally {
    await dbService.pool.close();
  }
}
