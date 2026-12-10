import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/model_param.dart';
import 'package:test/test.dart';

void main() {
  group('ModelParam', () {
    test(''
        'Given a FeatureParam, modelName, props, and tableName, '
        'When ModelParam.fromFeature is called, '
        'Then inherits feature hierarchy and sets model properties'
        '', () {
      const feature = FeatureParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
      );
      const props = [
        PropModel(type: 'int', name: 'id', defaultValue: '0'),
        PropModel(type: 'String', name: 'title', defaultValue: "''"),
      ];

      final result = ModelParam.fromFeature(
        feature: feature,
        modelName: 'note',
        props: props,
        tableName: 'notes',
      );

      expect(result.backendName, equals('delux_pos'));
      expect(result.backendPath, equals('/tmp/delux_pos'));
      expect(result.versionName, equals('v1'));
      expect(result.featureName, equals('note'));
      expect(result.modelName, equals('note'));
      expect(result.props, equals(props));
      expect(result.tableName, equals('notes'));
    });
  });
}
