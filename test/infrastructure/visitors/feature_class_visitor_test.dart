import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/feature_class_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('FeatureClassVisitor', () {
    test(''
        'Given Dart source containing the target class among other classes, '
        'When parsed with FeatureClassVisitor, '
        'Then records exact closing brace offset of targetClassName'
        '', () {
      const code = '''
        class OtherClass {}

        class NoteService {
          void existingMethod() {}
        }
      ''';

      final visitor = FeatureClassVisitor(targetClassName: 'NoteService');
      parseString(content: code).unit.accept(visitor);

      expect(visitor.classCloseBracketOffset, isNotNull);
      expect(code[visitor.classCloseBracketOffset!], equals('}'));
    });

    test(''
        'Given Dart source without the target class, '
        'When parsed with FeatureClassVisitor, '
        'Then leaves classCloseBracketOffset as null'
        '', () {
      const code = 'class OtherClass {}';

      final visitor = FeatureClassVisitor(targetClassName: 'NoteService');
      parseString(content: code).unit.accept(visitor);

      expect(visitor.classCloseBracketOffset, isNull);
    });
  });
}
