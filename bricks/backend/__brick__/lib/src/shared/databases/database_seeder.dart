import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:postgres/postgres.dart';

class DatabaseSeeder {
  final Pool _pool;
  final String seedsDir;

  final _log = Logger('DatabaseSeeder');

  DatabaseSeeder(this._pool, {this.seedsDir = 'seeds'});

  Future<void> seed() async {
    await _ensureTrackingTable();
    final appliedFiles = await _appliedSeedFiles();
    final dir = Directory(seedsDir);
    if (!await dir.exists()) {
      _log.warning('Directory "$seedsDir" not found. Skipping.');
      return;
    }

    final sqlFiles = await dir
        .list()
        .where((entity) => entity is File && entity.path.endsWith('.sql'))
        .cast<File>()
        .toList();
    sqlFiles.sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));

    var appliedCount = 0;
    for (final file in sqlFiles) {
      final filename = p.basename(file.path);
      if (appliedFiles.contains(filename)) continue;

      final sqlContent = (await file.readAsString()).trim();
      if (sqlContent.isEmpty) continue;

      _log.info('Running $filename ...');
      await _pool.runTx((session) async {
        await session.execute(sqlContent, queryMode: QueryMode.simple);
        await session.execute(
          Sql.named('INSERT INTO database_seeds (filename) VALUES (@filename)'),
          parameters: {'filename': filename},
        );
      });
      appliedCount++;
      _log.info('Completed: $filename');
    }

    if (appliedCount == 0) {
      _log.info('No pending seeds to apply.');
    } else {
      _log.info('Successfully applied $appliedCount seed(s).');
    }
  }

  Future<void> removeSeed(String target) async {
    final baseName = p.basenameWithoutExtension(target.trim());
    if (baseName.isEmpty ||
        !RegExp(r'^[a-z]+(_[a-z0-9]+)*$').hasMatch(baseName)) {
      throw ArgumentError('Seed name must use lowercase snake_case.');
    }

    final filename = '$baseName.sql';
    final file = File(p.join(seedsDir, filename));
    if (!await file.exists()) {
      _log.warning('Seed file "$filename" not found in "$seedsDir".');
      return;
    }

    final applied = await _isSeedApplied(filename);
    if (applied) {
      throw StateError(
        'Seed "$filename" has already been applied and cannot be removed. '
        'Create a new corrective seed instead.',
      );
    }

    await file.delete();
    _log.info('Removed unapplied seed: $filename');
  }

  Future<void> _ensureTrackingTable() async {
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS database_seeds (
        id SERIAL PRIMARY KEY,
        filename VARCHAR(255) NOT NULL UNIQUE,
        applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');
  }

  Future<Set<String>> _appliedSeedFiles() async {
    final rows = await _pool.execute(
      Sql.named('SELECT filename FROM database_seeds'),
    );
    return rows.map((row) => row[0] as String).toSet();
  }

  Future<bool> _isSeedApplied(String filename) async {
    final tableCheck = await _pool.execute(
      "SELECT to_regclass('public.database_seeds')",
    );
    if (tableCheck.first[0] == null) return false;

    final rows = await _pool.execute(
      Sql.named(
        'SELECT 1 FROM database_seeds WHERE filename = @filename LIMIT 1',
      ),
      parameters: {'filename': filename},
    );
    return rows.isNotEmpty;
  }
}
