import 'package:bsda_cli/core/extensions/version_param_x.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:test/test.dart';

void main() {
  group('VersionParamX', () {
    const version = VersionParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
      versionName: 'v1',
    );

    test(''
        'Given a VersionParam, '
        'When version paths are accessed, '
        'Then resolves version directory, injection, router, barrel, and hurl paths'
        '', () {
      expect(version.versionPath, equals('/tmp/delux_pos/lib/src/v1'));
      expect(
        version.injectionPath,
        equals('/tmp/delux_pos/lib/src/v1/v1_injection.dart'),
      );
      expect(
        version.routerPath,
        equals('/tmp/delux_pos/lib/src/v1/v1_router.dart'),
      );
      expect(version.barrelPath, equals('/tmp/delux_pos/lib/src/v1/v1.dart'));
      expect(version.versionHurlPath, equals('/tmp/delux_pos/test/hurl/v1'));
    });
  });
}
