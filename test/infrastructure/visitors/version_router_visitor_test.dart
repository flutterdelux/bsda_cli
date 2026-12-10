import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/version_router_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('VersionRouterVisitor', () {
    test(''
        'Given V1Router class with Router get router, '
        'When parsed with VersionRouterVisitor, '
        'Then records offset of return router statement'
        '', () {
      const code = '''
        class V1Router {
          Router get router {
            final router = Router();

            return router;
          }
        }
      ''';

      final visitor = VersionRouterVisitor(targetClassName: 'V1Router');
      parseString(content: code).unit.accept(visitor);

      expect(visitor.returnRouterOffset, isNotNull);
      expect(
        code.substring(visitor.returnRouterOffset!),
        startsWith('return router;'),
      );
    });
  });
}
