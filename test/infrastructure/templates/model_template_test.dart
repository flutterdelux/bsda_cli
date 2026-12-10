import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/model_param.dart';
import 'package:bsda_cli/infrastructure/templates/model_template.dart';
import 'package:test/test.dart';

void main() {
  group('ModelTemplate', () {
    test(''
        'Given a ModelParam with tableName, DateTime, double, nullable, and default properties, '
        'When build is called, '
        'Then generates Freezed class with tableName, col constants, converters, and @Default'
        '', () {
      const model = ModelParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        modelName: 'note',
        tableName: 'notes',
        props: [
          PropModel(type: 'int', name: 'id', defaultValue: ''),
          PropModel(type: 'String', name: 'title', defaultValue: ''),
          PropModel(type: 'double', name: 'rating', defaultValue: ''),
          PropModel(type: 'bool', name: 'is_pinned', defaultValue: 'false'),
          PropModel(type: 'DateTime', name: 'created_at', defaultValue: ''),
          PropModel(type: 'DateTime?', name: 'deleted_at', defaultValue: ''),
        ],
      );

      final result = ModelTemplate.build(model);

      expect(
        result,
        contains(
          "import '../../../shared/converters/date_time_converter.dart';",
        ),
      );
      expect(
        result,
        contains("import '../../../shared/converters/double_converter.dart';"),
      );
      expect(result, contains("static const tableName = 'notes';"));
      expect(result, contains("static const colId = 'id';"));
      expect(result, contains("static const colCreatedAt = 'created_at';"));
      expect(result, contains('required int id,'));
      expect(result, contains('@DoubleConverter() required double rating,'));
      expect(result, contains('@Default(false) bool isPinned,'));
      expect(
        result,
        contains('@DateTimeConverter() required DateTime createdAt,'),
      );
      expect(
        result,
        contains('@NullableDateTimeConverter() DateTime? deletedAt,'),
      );
    });

    test(''
        'Given a ModelParam without tableName or special converter types, '
        'When build is called, '
        'Then omits tableName constants and converter imports'
        '', () {
      const model = ModelParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        modelName: 'note_create_request',
        props: [
          PropModel(type: 'String', name: 'title', defaultValue: ''),
          PropModel(type: 'String?', name: 'content', defaultValue: ''),
        ],
      );

      final result = ModelTemplate.build(model);

      expect(result, isNot(contains('static const tableName')));
      expect(result, isNot(contains('date_time_converter.dart')));
      expect(result, isNot(contains('double_converter.dart')));
      expect(result, contains('required String title,'));
      expect(result, contains('String? content,'));
    });
  });
}
