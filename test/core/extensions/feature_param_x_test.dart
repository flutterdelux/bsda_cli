import 'package:bsda_cli/core/extensions/feature_param_x.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:test/test.dart';

void main() {
  group('FeatureParamX', () {
    const feature = FeatureParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
      versionName: 'v1',
      featureName: 'note_category',
    );

    test(''
        'Given a FeatureParam, '
        'When class, object, and file path getters are accessed, '
        'Then resolves PascalCase, camelCase, and feature paths'
        '', () {
      expect(feature.featurePascal, equals('NoteCategory'));
      expect(feature.repositoryClass, equals('NoteCategoryRepository'));
      expect(feature.serviceClass, equals('NoteCategoryService'));
      expect(feature.handlerClass, equals('NoteCategoryHandler'));
      expect(feature.repositoryObject, equals('noteCategoryRepository'));
      expect(feature.serviceObject, equals('noteCategoryService'));
      expect(feature.handlerObject, equals('noteCategoryHandler'));
      expect(
        feature.featurePath,
        equals('/tmp/delux_pos/lib/src/v1/note_category'),
      );
      expect(
        feature.repositoryPath,
        equals(
          '/tmp/delux_pos/lib/src/v1/note_category/repositories/note_category_repository.dart',
        ),
      );
      expect(
        feature.servicePath,
        equals(
          '/tmp/delux_pos/lib/src/v1/note_category/services/note_category_service.dart',
        ),
      );
      expect(
        feature.handlerPath,
        equals(
          '/tmp/delux_pos/lib/src/v1/note_category/handlers/note_category_handler.dart',
        ),
      );
      expect(
        feature.modelsPath,
        equals('/tmp/delux_pos/lib/src/v1/note_category/models'),
      );
      expect(
        feature.featureHurlPath,
        equals('/tmp/delux_pos/test/hurl/v1/note_category.hurl'),
      );
    });
  });
}
