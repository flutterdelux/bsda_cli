import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/presentation/resolvers/feature_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('FeatureResolver', () {
    const version = VersionParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
      versionName: 'v1',
    );

    test(''
        'Given valid snake_case feature name, '
        'When resolve is called, '
        'Then returns FeatureParam inheriting VersionParam'
        '', () {
      final result = FeatureResolver.resolve(
        data: {FeatureResolverKeys.feature: 'note_category'},
        version: version,
      );

      expect(result.featureName, equals('note_category'));
      expect(result.versionName, equals('v1'));
    });

    test(''
        'Given missing, non-string, or non-snake_case feature name, '
        'When resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => FeatureResolver.resolve(data: {}, version: version),
        throwsFormatException,
      );
      expect(
        () => FeatureResolver.resolve(
          data: {FeatureResolverKeys.feature: true},
          version: version,
        ),
        throwsFormatException,
      );
      expect(
        () => FeatureResolver.resolve(
          data: {FeatureResolverKeys.feature: 'NoteCategory'},
          version: version,
        ),
        throwsFormatException,
      );
    });
  });
}
