import 'package:bsda_cli/presentation/resolvers/backend_resolver.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('BackendResolver', () {
    test(''
        'Given valid snake_case backend name and default options, '
        'When resolve is called, '
        'Then returns BackendParam with default role ["user"] and resolved path'
        '', () {
      final result = BackendResolver.resolve(
        data: {BackendResolverKeys.name: 'delux_pos'},
        dirPath: '/tmp/projects',
      );

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals(p.join('/tmp/projects', 'delux_pos')));
      expect(result.roles, equals(['user']));
      expect(result.withDrb, isFalse);
      expect(result.withExample, isFalse);
    });

    test(''
        'Given custom roles list with duplicates and boolean flags, '
        'When resolve is called, '
        'Then trims, deduplicates roles, and preserves flags'
        '', () {
      final result = BackendResolver.resolve(
        data: {
          BackendResolverKeys.name: 'delux_pos',
          BackendResolverKeys.roles: ['admin', 'cashier', ' admin '],
          BackendResolverKeys.withDrb: true,
          BackendResolverKeys.withExample: true,
        },
        dirPath: '/tmp/projects',
      );

      expect(result.roles, equals(['admin', 'cashier']));
      expect(result.withDrb, isTrue);
      expect(result.withExample, isTrue);
    });

    test(''
        'Given comma-separated roles string, '
        'When resolve is called, '
        'Then splits and trims roles accurately'
        '', () {
      final result = BackendResolver.resolve(
        data: {
          BackendResolverKeys.name: 'delux_pos',
          BackendResolverKeys.roles: 'owner, manager, ',
        },
        dirPath: '/tmp/projects',
      );

      expect(result.roles, equals(['owner', 'manager']));
    });

    test(''
        'Given missing, non-string, or non-snake_case backend name, '
        'When resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => BackendResolver.resolve(data: {}, dirPath: '/tmp/projects'),
        throwsFormatException,
      );
      expect(
        () => BackendResolver.resolve(
          data: {BackendResolverKeys.name: 123},
          dirPath: '/tmp/projects',
        ),
        throwsFormatException,
      );
      expect(
        () => BackendResolver.resolve(
          data: {BackendResolverKeys.name: 'DeluxPos'},
          dirPath: '/tmp/projects',
        ),
        throwsFormatException,
      );
    });
  });
}
