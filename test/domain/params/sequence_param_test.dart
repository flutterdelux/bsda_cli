import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:test/test.dart';

void main() {
  group('SequenceParam', () {
    test(''
        'Given a FeatureParam and sequence arguments, '
        'When SequenceParam.fromFeature is called, '
        'Then inherits feature hierarchy and sets sequence properties with defaults'
        '', () {
      const feature = FeatureParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
      );

      final result = SequenceParam.fromFeature(
        feature: feature,
        sequenceName: 'create_note',
        action: HttpAction.post,
        routePath: '/notes',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_create_request',
        withHurl: true,
      );

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals('/tmp/delux_pos'));
      expect(result.versionName, equals('v1'));
      expect(result.featureName, equals('note'));
      expect(result.sequenceName, equals('create_note'));
      expect(result.action, equals(HttpAction.post));
      expect(result.routePath, equals('/notes'));
      expect(result.isList, isFalse);
      expect(result.modelName, equals('note'));
      expect(result.reqModelName, equals('note_create_request'));
      expect(result.withHurl, isTrue);
    });
  });
}
