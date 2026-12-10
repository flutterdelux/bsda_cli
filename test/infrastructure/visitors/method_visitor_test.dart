import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/method_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('MethodVisitor', () {
    test(''
        'Given a target class containing the target method, '
        'When parsed with MethodVisitor, '
        'Then captures exact methodRange'
        '', () {
      const code = '''
        class NoteService {
          Future<void> firstMethod() async {}

          Future<void> deleteNote(int id) async {
            print(id);
          }
        }
      ''';

      final visitor = MethodVisitor(
        targetClassName: 'NoteService',
        targetMethodName: 'deleteNote',
      );
      parseString(content: code).unit.accept(visitor);

      expect(visitor.methodRange, isNotNull);
      final snippet = code.substring(
        visitor.methodRange!.offset,
        visitor.methodRange!.end,
      );
      expect(snippet, startsWith('Future<void> deleteNote'));
      expect(snippet, endsWith('}'));
    });

    test(''
        'Given a method with same name in a different class, '
        'When parsed with MethodVisitor, '
        'Then ignores other classes and leaves methodRange null'
        '', () {
      const code = '''
        class OtherService {
          Future<void> deleteNote(int id) async {}
        }
      ''';

      final visitor = MethodVisitor(
        targetClassName: 'NoteService',
        targetMethodName: 'deleteNote',
      );
      parseString(content: code).unit.accept(visitor);

      expect(visitor.methodRange, isNull);
    });
  });
}
