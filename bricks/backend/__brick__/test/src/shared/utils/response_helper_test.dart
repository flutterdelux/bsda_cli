import 'dart:convert';

import 'package:{{backend_name}}/src/shared/models/pagination_meta.dart';
import 'package:{{backend_name}}/src/shared/utils/response_helper.dart';
import 'package:test/test.dart';

void main() {
  group('ResponseHelper', () {
    test(''
        'Given resource name and data, '
        'When created is called, '
        'Then returns 201 with capitalized message and data'
        '', () async {
      final response = ResponseHelper.created(
        resource: 'note',
        data: {'id': 1},
      );
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(201));
      expect(body['message'], equals('Note created successfully.'));
      expect(body['data'], equals({'id': 1}));
    });

    test(''
        'Given resource name and data, '
        'When updated is called, '
        'Then returns 200 with capitalized message and data'
        '', () async {
      final response = ResponseHelper.updated(
        resource: 'note',
        data: {'id': 1, 'title': 'Updated'},
      );
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(200));
      expect(body['message'], equals('Note updated successfully.'));
      expect(body['data'], equals({'id': 1, 'title': 'Updated'}));
    });

    test(''
        'Given resource name, '
        'When deleted is called, '
        'Then returns 204 with empty body'
        '', () async {
      final response = ResponseHelper.deleted(resource: 'note');

      expect(response.statusCode, equals(204));
      expect(await response.readAsString(), isEmpty);
    });

    test(''
        'Given resource name and data, '
        'When found is called, '
        'Then returns 200 with found message'
        '', () async {
      final response = ResponseHelper.found(resource: 'note', data: {'id': 1});
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(200));
      expect(body['message'], equals('Note found successfully.'));
      expect(body['data'], equals({'id': 1}));
    });

    test(''
        'Given resource name, '
        'When notFound is called, '
        'Then returns 404 with RESOURCE_NOT_FOUND code'
        '', () async {
      final response = ResponseHelper.notFound(resource: 'note');
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(404));
      expect(body['code'], equals('RESOURCE_NOT_FOUND'));
      expect(body['message'], equals('Note not found.'));
    });

    test(''
        'Given resource name, PaginationMeta, and list data, '
        'When pagination is called, '
        'Then returns 200 with meta and data'
        '', () async {
      const meta = PaginationMeta(
        page: 1,
        pageSize: 10,
        totalItems: 25,
        totalPages: 3,
      );
      final response = ResponseHelper.pagination(
        resource: 'note',
        meta: meta,
        data: [
          {'id': 1},
        ],
      );
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(200));
      expect(body['message'], equals('Note fetched successfully'));
      expect(body['meta'], equals(meta.toJson()));
      expect(body['data'], hasLength(1));
    });

    test(''
        'Given supported HTTP methods, '
        'When methodNotAllowedExcept is called, '
        'Then returns 405 with Allow header and METHOD_NOT_ALLOWED code'
        '', () async {
      final response = ResponseHelper.methodNotAllowedExcept(['GET', 'POST']);
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(405));
      expect(response.headers['Allow'], equals('GET, POST'));
      expect(body['code'], equals('METHOD_NOT_ALLOWED'));
    });

    test(''
        'Given no arguments, '
        'When unauthenticated is called, '
        'Then returns 401 with UNAUTHENTICATED code'
        '', () async {
      final response = ResponseHelper.unauthenticated();
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(401));
      expect(body['code'], equals('UNAUTHENTICATED'));
    });

    test(''
        'Given no arguments, '
        'When forbidden is called, '
        'Then returns 403 with FORBIDDEN code'
        '', () async {
      final response = ResponseHelper.forbidden();
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(403));
      expect(body['code'], equals('FORBIDDEN'));
    });

    test(''
        'Given validation errors list, '
        'When validationError is called, '
        'Then returns 400 with VALIDATION_ERROR code and errors'
        '', () async {
      final response = ResponseHelper.validationError(['title is required']);
      final body = jsonDecode(await response.readAsString()) as Map;

      expect(response.statusCode, equals(400));
      expect(body['code'], equals('VALIDATION_ERROR'));
      expect(body['errors'], equals(['title is required']));
    });
  });
}
