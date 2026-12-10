import 'package:bsda_cli/core/extensions/migration_param_x.dart';
import 'package:bsda_cli/domain/params/migration_param.dart';
import 'package:test/test.dart';

void main() {
  group('MigrationParamX', () {
    test(''
        'Given a MigrationParam, '
        'When migrationsDir is accessed, '
        'Then returns backend migrations directory path'
        '', () {
      const migration = MigrationParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        migrationName: 'create_notes_table',
      );

      expect(migration.migrationsDir, equals('/tmp/delux_pos/migrations'));
    });
  });
}
