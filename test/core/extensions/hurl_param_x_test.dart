import 'package:bsda_cli/core/extensions/hurl_param_x.dart';
import 'package:bsda_cli/domain/params/hurl_param.dart';
import 'package:test/test.dart';

void main() {
  group('HurlParamX', () {
    test(''
        'Given HurlParam with neither versionName nor featureName, '
        'When targetHurlPath is accessed, '
        'Then returns root test/hurl path'
        '', () {
      const hurl = HurlParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );

      expect(hurl.targetHurlPath, equals('/tmp/delux_pos/test/hurl'));
    });

    test(''
        'Given HurlParam with versionName only, '
        'When targetHurlPath is accessed, '
        'Then returns version Hurl directory path'
        '', () {
      const hurl = HurlParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
      );

      expect(hurl.versionHurlPath, equals('/tmp/delux_pos/test/hurl/v1'));
      expect(hurl.targetHurlPath, equals('/tmp/delux_pos/test/hurl/v1'));
    });

    test(''
        'Given HurlParam with both versionName and featureName, '
        'When targetHurlPath is accessed, '
        'Then returns specific feature .hurl file path'
        '', () {
      const hurl = HurlParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
      );

      expect(
        hurl.featureHurlPath,
        equals('/tmp/delux_pos/test/hurl/v1/note.hurl'),
      );
      expect(
        hurl.targetHurlPath,
        equals('/tmp/delux_pos/test/hurl/v1/note.hurl'),
      );
    });
  });
}
