import '../../core/constants/rules.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/migration_param.dart';

abstract final class MigrationResolverKeys {
  static const migration = 'migration';
}

abstract final class MigrationResolver {
  static MigrationParam resolve({
    required Map<String, dynamic> data,
    required BackendParam backend,
  }) {
    final rawMigration = data[MigrationResolverKeys.migration];
    if (rawMigration == null) {
      throw const FormatException('Migration name is required.');
    }
    if (rawMigration is! String) {
      throw const FormatException('Migration name must be String type.');
    }

    final migrationName = rawMigration.trim();
    if (!Rules.migrationRegExp.hasMatch(migrationName)) {
      throw FormatException(
        'Invalid migration name format: "$migrationName". '
        'Must be valid snake_case (e.g., create_notes_table).',
      );
    }

    return MigrationParam.fromBackend(
      backend: backend,
      migrationName: migrationName,
    );
  }
}
