import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/resolvers/migration_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('MigrationResolver', () {
    const backend = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    test(''
        'Given valid snake_case migration name, '
        'When resolve is called, '
        'Then returns MigrationParam'
        '', () {
      final result = MigrationResolver.resolve(
        data: {MigrationResolverKeys.migration: 'create_notes_table'},
        backend: backend,
      );

      expect(result.migrationName, equals('create_notes_table'));
    });

    test(''
        'Given missing, non-string, or non-snake_case migration name, '
        'When resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => MigrationResolver.resolve(data: {}, backend: backend),
        throwsFormatException,
      );
      expect(
        () => MigrationResolver.resolve(
          data: {MigrationResolverKeys.migration: 42},
          backend: backend,
        ),
        throwsFormatException,
      );
      expect(
        () => MigrationResolver.resolve(
          data: {MigrationResolverKeys.migration: 'CreateNotesTable'},
          backend: backend,
        ),
        throwsFormatException,
      );
    });
  });
}
