import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/infrastructure/templates/version_template.dart';
import 'package:test/test.dart';

void main() {
  group('VersionTemplate', () {
    const version = VersionParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
      versionName: 'v1',
    );

    test(''
        'Given a VersionParam, '
        'When buildRouter, buildInjection, and buildBarrel are called, '
        'Then generates V1Router, registerV1Dependencies, and barrel exports'
        '', () {
      final router = VersionTemplate.buildRouter(version);
      final injection = VersionTemplate.buildInjection(version);
      final barrel = VersionTemplate.buildBarrel(version);

      expect(router, contains('class V1Router'));
      expect(router, contains('Router get router'));
      expect(injection, contains('void registerV1Dependencies()'));
      expect(barrel, contains("export 'v1_injection.dart';"));
      expect(barrel, contains("export 'v1_router.dart';"));
    });
  });
}
