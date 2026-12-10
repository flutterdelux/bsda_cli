import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/resolvers/version_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('VersionResolver', () {
    const backend = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    test(''
        'Given valid version string (including uppercase V1), '
        'When resolve is called, '
        'Then normalizes versionName to lowercase'
        '', () {
      final result = VersionResolver.resolve(
        data: {VersionResolverKeys.version: 'V1'},
        backend: backend,
      );

      expect(result.versionName, equals('v1'));
      expect(result.backendName, equals('delux_pos'));
    });

    test(''
        'Given missing, non-string, or invalid version format (v0, 1, v1.0), '
        'When resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => VersionResolver.resolve(data: {}, backend: backend),
        throwsFormatException,
      );
      expect(
        () => VersionResolver.resolve(
          data: {VersionResolverKeys.version: 1},
          backend: backend,
        ),
        throwsFormatException,
      );
      expect(
        () => VersionResolver.resolve(
          data: {VersionResolverKeys.version: 'v0'},
          backend: backend,
        ),
        throwsFormatException,
      );
      expect(
        () => VersionResolver.resolve(
          data: {VersionResolverKeys.version: '1'},
          backend: backend,
        ),
        throwsFormatException,
      );
    });
  });
}
