import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:postgres/postgres.dart';

class DatabaseMigrator {
  final Pool _pool;
  final String migrationsDir;

  final _log = Logger('DatabaseMigrator');

  DatabaseMigrator(this._pool, {this.migrationsDir = 'migrations'});

  /// Drops all objects in the public schema and recreates it for a fresh run.
  /// This is intentionally destructive; the CLI protects production with an
  /// explicit --force requirement when IS_PROD=true.
  Future<void> fresh() async {
    _log.warning(
      'Dropping and recreating schema "public". All schema objects and data will be removed.',
    );
    await _pool.execute('DROP SCHEMA IF EXISTS public CASCADE');
    await _pool.execute('CREATE SCHEMA public AUTHORIZATION CURRENT_USER');
    await _pool.execute('GRANT USAGE ON SCHEMA public TO PUBLIC');
  }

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
        await session.execute(sqlContent, queryMode: QueryMode.simple);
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

  Future<void> removeMigration(String target) async {
    final baseName = p.basenameWithoutExtension(target.trim());
    if (baseName.isEmpty) {
      throw ArgumentError('Migration name or path cannot be empty.');
    }

    final filename = '$baseName.sql';
    final file = File(p.join(migrationsDir, filename));

    if (!await file.exists()) {
      _log.warning('Migration file "$filename" not found in "$migrationsDir".');
      return;
    }

    final applied = await _isMigrationApplied(filename);
    if (applied) {
      throw StateError(
        'Migration "$filename" has already been applied to the database and cannot be removed. '
        'Create a rollback migration instead.',
      );
    }

    await file.delete();
    _log.info('Removed unapplied migration: $filename');
  }

  Future<bool> _isMigrationApplied(String filename) async {
    final tableCheck = await _pool.execute(
      "SELECT to_regclass('public.schema_migrations')",
    );
    if (tableCheck.first[0] == null) return false;

    final rows = await _pool.execute(
      Sql.named(
        'SELECT 1 FROM schema_migrations WHERE filename = @filename LIMIT 1',
      ),
      parameters: {'filename': filename},
    );
    return rows.isNotEmpty;
  }
}
