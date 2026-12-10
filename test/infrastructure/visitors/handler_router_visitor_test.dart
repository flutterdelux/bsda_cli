import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/handler_router_visitor.dart';
import 'package:test/test.dart';

void main() {
  const handlerCode = '''
    class NoteHandler {
      Router get router {
        final router = Router();

        router.get('/notes', _getNoteList);
        router.post('/notes', _createNote);
        router.all('/notes', (_) => ResponseHelper.methodNotAllowedExcept(['GET', 'POST']));
        router.get('/notes/<id>', _getNoteDetail);

        return router;
      }
    }
  ''';

  group('HandlerRouterVisitor', () {
    test(''
        'Given targetRoutePath on a path with existing HTTP methods and router.all, '
        'When parsed with HandlerRouterVisitor, '
        'Then collects activeMethodsForPath, existingAllRouteRange, and returnRouterOffset'
        '', () {
      final visitor = HandlerRouterVisitor(
        targetClassName: 'NoteHandler',
        targetRoutePath: '/notes',
      );
      parseString(content: handlerCode).unit.accept(visitor);

      expect(visitor.classCloseBracketOffset, isNotNull);
      expect(visitor.returnRouterOffset, isNotNull);
      expect(visitor.activeMethodsForPath, equals(['GET', 'POST']));
      expect(visitor.existingAllRouteRange, isNotNull);
    });

    test(''
        'Given targetHandlerMethod without targetRoutePath (removal flow), '
        'When parsed with HandlerRouterVisitor, '
        'Then resolves routePath, targetRouteRange, and activeMethodsForPath'
        '', () {
      final visitor = HandlerRouterVisitor(
        targetClassName: 'NoteHandler',
        targetHandlerMethod: '_createNote',
      );
      parseString(content: handlerCode).unit.accept(visitor);

      expect(visitor.resolvedRoutePath, equals('/notes'));
      expect(visitor.targetRouteRange, isNotNull);
      final removedStatement = handlerCode.substring(
        visitor.targetRouteRange!.offset,
        visitor.targetRouteRange!.end,
      );
      expect(removedStatement, contains("router.post('/notes', _createNote);"));
      expect(visitor.activeMethodsForPath, equals(['GET', 'POST']));
    });
  });
}
