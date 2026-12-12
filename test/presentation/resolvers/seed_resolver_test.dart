import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/seed_param.dart';
import 'package:bsda_cli/presentation/resolvers/seed_resolver.dart';
import 'package:test/test.dart';

void main() {
  const backend = BackendParam(
    backendName: 'notes_api',
    backendPath: '/tmp/notes_api',
  );

  group('SeedResolver', () {
    test('resolves and trims a valid seed name', () {
      final result = SeedResolver.resolve(
        data: {SeedResolverKeys.seed: ' initial_roles '},
        backend: backend,
      );

      expect(result, isA<SeedParam>());
      expect(result.seedName, 'initial_roles');
      expect(result.backendPath, backend.backendPath);
    });

    test('rejects a missing seed name', () {
      expect(
        () => SeedResolver.resolve(data: {}, backend: backend),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a non-string seed name', () {
      expect(
        () => SeedResolver.resolve(
          data: {SeedResolverKeys.seed: 42},
          backend: backend,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects invalid seed names', () {
      for (final name in ['InitialRoles', 'initial-roles', '1_seed', '']) {
        expect(
          () => SeedResolver.resolve(
            data: {SeedResolverKeys.seed: name},
            backend: backend,
          ),
          throwsA(isA<FormatException>()),
          reason: 'Expected "$name" to be rejected',
        );
      }
    });
  });
}
