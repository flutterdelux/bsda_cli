import 'dart:convert';

import 'package:{{backend_name}}/src/shared/errors/app_exception.dart';
import 'package:{{backend_name}}/src/shared/middlewares/error_handler_middleware.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const host = 'localhost';
  const port = 8080;
  final baseUrl = 'http://$host:$port';

  group('errorHandlerMiddleware', () {
    final dummyRequest = Request('GET', Uri.parse('$baseUrl/notes'));

    test(''
        'Given an innerHandler that succeeds, '
        'When errorHandlerMiddleware handles the request, '
        'Then returns the original response'
        '', () async {
      final handler = const Pipeline()
          .addMiddleware(errorHandlerMiddleware())
          .addHandler((_) => Response.ok('OK'));

      final response = await handler(dummyRequest);

      expect(response.statusCode, equals(200));
      expect(await response.readAsString(), equals('OK'));
    });

    test(''
        'Given an innerHandler that throws NotFoundException, '
        'When errorHandlerMiddleware handles the request, '
        'Then returns 404 JSON response'
        '', () async {
      final handler = const Pipeline()
          .addMiddleware(errorHandlerMiddleware())
          .addHandler((_) => throw const NotFoundException(resource: 'Note'));

      final response = await handler(dummyRequest);
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(404));
      expect(body['code'], equals('RESOURCE_NOT_FOUND'));
      expect(body['message'], equals('Note not found.'));
    });

    test(''
        'Given an innerHandler that throws ConflictException, '
        'When errorHandlerMiddleware handles the request, '
        'Then returns 409 JSON response with errors'
        '', () async {
      final handler = const Pipeline()
          .addMiddleware(errorHandlerMiddleware())
          .addHandler(
            (_) => throw const ConflictException(
              message: 'Duplicate note.',
              errors: ['title already exists'],
            ),
          );

      final response = await handler(dummyRequest);
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(409));
      expect(body['code'], equals('CONFLICT'));
      expect(body['message'], equals('Duplicate note.'));
      expect(body['errors'], equals(['title already exists']));
    });

    test(''
        'Given an innerHandler that throws an unexpected Exception, '
        'When errorHandlerMiddleware handles the request, '
        'Then returns 500 INTERNAL_SERVER_ERROR JSON response'
        '', () async {
      final handler = const Pipeline()
          .addMiddleware(errorHandlerMiddleware())
          .addHandler((_) => throw StateError('Database connection lost'));

      final response = await handler(dummyRequest);
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(500));
      expect(body['code'], equals('INTERNAL_SERVER_ERROR'));
    });
  });
}
