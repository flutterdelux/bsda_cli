import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:postgres/postgres.dart';

class DatabaseMigrator {
  final Pool _pool;
  final String migrationsDir;

  final _log = Logger('DatabaseMigrator');

  DatabaseMigrator(this._pool, {this.migrationsDir = 'migrations'});

  Future<void> migrate() async {
    // 1. Ensure the migration tracking table exists.
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS schema_migrations (
        id SERIAL PRIMARY KEY,
        filename VARCHAR(255) NOT NULL UNIQUE,
        applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    // 2. Fetch the list of already applied migrations.
    final appliedRows = await _pool.execute(
      Sql.named('SELECT filename FROM schema_migrations'),
    );
    final appliedFiles = appliedRows.map((row) => row[0] as String).toSet();

    // 3. Read .sql files from the migrations directory sequentially.
    final dir = Directory(migrationsDir);
    if (!await dir.exists()) {
      _log.warning('Directory "$migrationsDir" not found. Skipping.');
      return;
    }

    final sqlFiles = await dir
        .list()
        .where((entity) => entity is File && entity.path.endsWith('.sql'))
        .cast<File>()
        .toList();

    sqlFiles.sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));

    // 4. Execute only unapplied migration files.
    int appliedCount = 0;
    for (final file in sqlFiles) {
      final filename = p.basename(file.path);
      if (appliedFiles.contains(filename)) {
        continue;
      }

      final sqlContent = (await file.readAsString()).trim();
      if (sqlContent.isEmpty) {
        continue;
      }

      _log.info('Running $filename ...');

      await _pool.runTx((session) async {
        await session.execute(sqlContent);
        await session.execute(
          Sql.named(
            'INSERT INTO schema_migrations (filename) VALUES (@filename)',
          ),
          parameters: {'filename': filename},
        );
      });

      appliedCount++;
      _log.info('Completed: $filename');
    }

    if (appliedCount == 0) {
      _log.info('Database is up to date. No new migrations to apply.');
    } else {
      _log.info('Successfully applied $appliedCount migration(s).');
    }
  }
}
