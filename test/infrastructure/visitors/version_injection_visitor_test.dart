import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/version_injection_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('VersionInjectionVisitor', () {
    test(''
        'Given registerV1Dependencies function, '
        'When parsed with VersionInjectionVisitor, '
        'Then captures bodyCloseBracketOffset at closing brace'
        '', () {
      const code = '''
        void registerV1Dependencies() {
          // existing registrations
        }
      ''';

      final visitor = VersionInjectionVisitor(
        targetFunctionName: 'registerV1Dependencies',
      );
      parseString(content: code).unit.accept(visitor);

      expect(visitor.bodyCloseBracketOffset, isNotNull);
      expect(code[visitor.bodyCloseBracketOffset!], equals('}'));
    });
  });
}
