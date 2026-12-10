import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:test/test.dart';

void main() {
  group('FeatureParam', () {
    test(''
        'Given a VersionParam and featureName, '
        'When FeatureParam.fromVersion is called, '
        'Then inherits version and backend properties and sets featureName'
        '', () {
      const version = VersionParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
      );

      final result = FeatureParam.fromVersion(
        version: version,
        featureName: 'note',
      );

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals('/tmp/delux_pos'));
      expect(result.versionName, equals('v1'));
      expect(result.featureName, equals('note'));
    });
  });
}
