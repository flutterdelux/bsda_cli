import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/presentation/resolvers/model_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('ModelResolver', () {
    const feature = FeatureParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
      versionName: 'v1',
      featureName: 'note',
    );

    test(''
        'Given valid model name, prop list, and table name, '
        'When resolve is called in generation mode, '
        'Then returns ModelParam with parsed props and tableName'
        '', () {
      final result = ModelResolver.resolve(
        data: {
          ModelResolverKeys.model: 'note',
          ModelResolverKeys.prop: ['int:id', 'String:title'],
          ModelResolverKeys.table: 'notes',
        },
        feature: feature,
      );

      expect(result.modelName, equals('note'));
      expect(result.tableName, equals('notes'));
      expect(result.props, hasLength(2));
    });

    test(''
        'Given missing prop list or invalid table name in generation mode, '
        'When resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => ModelResolver.resolve(
          data: {ModelResolverKeys.model: 'note'},
          feature: feature,
        ),
        throwsFormatException,
      );
      expect(
        () => ModelResolver.resolve(
          data: {
            ModelResolverKeys.model: 'note',
            ModelResolverKeys.prop: ['int:id'],
            ModelResolverKeys.table: 'InvalidTable',
          },
          feature: feature,
        ),
        throwsFormatException,
      );
    });

    test(''
        'Given only model name when isRemoval is true, '
        'When resolve is called, '
        'Then skips prop validation and returns ModelParam'
        '', () {
      final result = ModelResolver.resolve(
        data: {ModelResolverKeys.model: 'note'},
        feature: feature,
        isRemoval: true,
      );

      expect(result.modelName, equals('note'));
      expect(result.props, isEmpty);
    });
  });
}
