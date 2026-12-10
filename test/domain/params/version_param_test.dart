import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:test/test.dart';

void main() {
  group('VersionParam', () {
    test(''
        'Given a BackendParam and versionName, '
        'When VersionParam.fromBackend is called, '
        'Then inherits backend properties and sets versionName'
        '', () {
      const backend = BackendParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );

      final result = VersionParam.fromBackend(
        backend: backend,
        versionName: 'v1',
      );

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals('/tmp/delux_pos'));
      expect(result.versionName, equals('v1'));
    });
  });
}
