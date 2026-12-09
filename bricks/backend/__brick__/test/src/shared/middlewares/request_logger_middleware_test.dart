import 'package:{{backend_name}}/src/shared/middlewares/request_logger_middleware.dart';
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const host = 'localhost';
  const port = 8080;
  final baseUrl = 'http://$host:$port';

  group('requestLoggerMiddleware', () {
    final records = <LogRecord>[];

    setUp(() {
      records.clear();
      Logger.root.level = Level.ALL;
    });

    test(''
        'Given a request returning 200 OK, '
        'When requestLoggerMiddleware handles the request, '
        'Then logs at INFO level with method, path, and status code'
        '', () async {
      final sub = Logger.root.onRecord.listen(records.add);
      addTearDown(sub.cancel);

      final handler = const Pipeline()
          .addMiddleware(requestLoggerMiddleware())
          .addHandler((_) => Response.ok('OK'));

      final response = await handler(
        Request('GET', Uri.parse('$baseUrl/health')),
      );

      expect(response.statusCode, equals(200));
      expect(records, hasLength(1));
      expect(records.first.level, equals(Level.INFO));
      expect(records.first.loggerName, equals('HTTP'));
      expect(records.first.message, contains('GET /health [200]'));
    });

    test(''
        'Given a request returning 404 Not Found, '
        'When requestLoggerMiddleware handles the request, '
        'Then logs at WARNING level'
        '', () async {
      final sub = Logger.root.onRecord.listen(records.add);
      addTearDown(sub.cancel);

      final handler = const Pipeline()
          .addMiddleware(requestLoggerMiddleware())
          .addHandler((_) => Response.notFound('Not Found'));

      final response = await handler(
        Request('GET', Uri.parse('$baseUrl/missing')),
      );

      expect(response.statusCode, equals(404));
      expect(records.first.level, equals(Level.WARNING));
      expect(records.first.message, contains('GET /missing [404]'));
    });

    test(''
        'Given a request returning 500 Internal Server Error, '
        'When requestLoggerMiddleware handles the request, '
        'Then logs at SEVERE level'
        '', () async {
      final sub = Logger.root.onRecord.listen(records.add);
      addTearDown(sub.cancel);

      final handler = const Pipeline()
          .addMiddleware(requestLoggerMiddleware())
          .addHandler((_) => Response.internalServerError());

      final response = await handler(
        Request('POST', Uri.parse('$baseUrl/crash')),
      );

      expect(response.statusCode, equals(500));
      expect(records.first.level, equals(Level.SEVERE));
      expect(records.first.message, contains('POST /crash [500]'));
    });
  });
}
