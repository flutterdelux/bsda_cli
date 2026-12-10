import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/server_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('ServerVisitor', () {
    test(''
        'Given a server main function with setupGlobalDependencies and rootRouter mounts, '
        'When parsed with ServerVisitor, '
        'Then records setupGlobalDiEndOffset and lastRootRouterStatementEndOffset'
        '', () {
      const code = '''
        Future<void> main() async {
          await setupGlobalDependencies(dbClient);

          final rootRouter = Router()
            ..get('/health', (_) => Response.ok('OK'));

          rootRouter.mount('/api/v1', V1Router().router.call);
        }
      ''';

      final visitor = ServerVisitor();
      parseString(content: code).unit.accept(visitor);

      expect(visitor.setupGlobalDiEndOffset, isNotNull);
      expect(visitor.lastRootRouterStatementEndOffset, isNotNull);
      expect(
        visitor.lastRootRouterStatementEndOffset!,
        greaterThan(visitor.setupGlobalDiEndOffset!),
      );
    });
  });
}
