import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/resolvers/hurl_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('HurlResolver', () {
    const backend = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    test(''
        'Given valid ver, feature, and detail flag, '
        'When resolve is called, '
        'Then normalizes versionName and preserves featureName and isDetail'
        '', () {
      final result = HurlResolver.resolve(
        data: {
          HurlResolverKeys.version: 'V1',
          HurlResolverKeys.feature: 'note',
          HurlResolverKeys.isDetail: true,
        },
        backend: backend,
      );

      expect(result.versionName, equals('v1'));
      expect(result.featureName, equals('note'));
      expect(result.isDetail, isTrue);
    });

    test(''
        'Given feature without ver, '
        'When resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => HurlResolver.resolve(
          data: {HurlResolverKeys.feature: 'note'},
          backend: backend,
        ),
        throwsFormatException,
      );
    });
  });
}
