import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/model_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('ModelVisitor', () {
    test(''
        'Given a Freezed model class with static tableName, defaults, and private constructor, '
        'When parsed with ModelVisitor, '
        'Then detects hasTableName true and extracts snake_case props'
        '', () {
      const code = '''
        @freezed
        abstract class Note with _\$Note {
          static const tableName = 'notes';
          static const colId = 'id';

          const Note._();

          const factory Note({
            required int id,
            required String title,
            @Default(false) bool isPinned,
            DateTime? deletedAt,
          }) = _Note;

          factory Note.fromJson(Map<String, dynamic> json) => _\$NoteFromJson(json);
        }
      ''';

      final visitor = ModelVisitor();
      parseString(content: code).unit.accept(visitor);

      expect(visitor.hasTableName, isTrue);
      expect(visitor.props, hasLength(4));
      expect(visitor.props[0].name, equals('id'));
      expect(visitor.props[0].type, equals('int'));
      expect(visitor.props[1].name, equals('title'));
      expect(visitor.props[2].name, equals('is_pinned'));
      expect(visitor.props[2].defaultValue, equals('false'));
      expect(visitor.props[3].name, equals('deleted_at'));
      expect(visitor.props[3].type, equals('DateTime?'));
    });

    test(''
        'Given a standard class using this.field constructor without tableName, '
        'When parsed with ModelVisitor, '
        'Then sets hasTableName false and resolves field types from body declarations'
        '', () {
      const code = '''
        class NoteRequest {
          final String noteTitle;
          final int? maxCount;

          const NoteRequest({
            required this.noteTitle,
            this.maxCount = 10,
          });
        }
      ''';

      final visitor = ModelVisitor();
      parseString(content: code).unit.accept(visitor);

      expect(visitor.hasTableName, isFalse);
      expect(visitor.props, hasLength(2));
      expect(visitor.props[0].name, equals('note_title'));
      expect(visitor.props[0].type, equals('String'));
      expect(visitor.props[1].name, equals('max_count'));
      expect(visitor.props[1].type, equals('int?'));
      expect(visitor.props[1].defaultValue, equals('10'));
    });
  });
}
