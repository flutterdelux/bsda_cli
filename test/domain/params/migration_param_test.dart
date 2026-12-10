import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/migration_param.dart';
import 'package:test/test.dart';

void main() {
  group('MigrationParam', () {
    test(''
        'Given a BackendParam and migrationName, '
        'When MigrationParam.fromBackend is called, '
        'Then inherits backend properties and sets migrationName'
        '', () {
      const backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );

      final result = MigrationParam.fromBackend(
        backend: backend,
        migrationName: 'create_notes_table',
      );

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals('/tmp/delux_pos'));
      expect(result.migrationName, equals('create_notes_table'));
    });
  });
}
