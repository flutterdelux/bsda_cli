import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/hurl_param.dart';
import 'package:test/test.dart';

void main() {
  group('HurlParam', () {
    test(''
        'Given a BackendParam without optional parameters, '
        'When HurlParam.fromBackend is called, '
        'Then defaults versionName and featureName to null and isDetail to false'
        '', () {
      const backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );

      final result = HurlParam.fromBackend(backend: backend);

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals('/tmp/delux_pos'));
      expect(result.versionName, isNull);
      expect(result.featureName, isNull);
      expect(result.isDetail, isFalse);
    });

    test(''
        'Given a BackendParam with versionName, featureName, and isDetail true, '
        'When HurlParam.fromBackend is called, '
        'Then preserves all provided values'
        '', () {
      const backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );

      final result = HurlParam.fromBackend(
        backend: backend,
        versionName: 'v1',
        featureName: 'note',
        isDetail: true,
      );

      expect(result.versionName, equals('v1'));
      expect(result.featureName, equals('note'));
      expect(result.isDetail, isTrue);
    });
  });
}
