import 'package:{{backend_name}}/src/shared/models/response_body.dart';
import 'package:test/test.dart';

void main() {
  group('ResponseBody', () {
    group('ResponseBody.success', () {
      test(''
          'Given message, meta, and data, '
          'When toOrderedJson is called, '
          'Then returns map with keys ordered as message, meta, data without runtimeType'
          '', () {
        const body = ResponseBody.success(
          message: 'Notes fetched successfully.',
          meta: {'page': 1},
          data: [
            {'id': 1},
          ],
        );

        final result = body.toOrderedJson();

        expect(result.keys.toList(), equals(['message', 'meta', 'data']));
        expect(result['message'], equals('Notes fetched successfully.'));
        expect(result['meta'], equals({'page': 1}));
        expect(
          result['data'],
          equals([
            {'id': 1},
          ]),
        );
      });

      test(''
          'Given a success JSON map with runtimeType, '
          'When fromJson is called, '
          'Then parses into ResponseBody.success'
          '', () {
        final json = {
          'runtimeType': 'success',
          'message': 'OK',
          'data': {'id': 10},
        };

        final result = ResponseBody.fromJson(json);

        expect(
          result,
          equals(const ResponseBody.success(message: 'OK', data: {'id': 10})),
        );
      });
    });

    group('ResponseBody.error', () {
      test(''
          'Given message, code, and errors, '
          'When toOrderedJson is called, '
          'Then returns map with keys ordered as message, code, errors without runtimeType'
          '', () {
        const body = ResponseBody.error(
          message: 'Validation failed.',
          code: 'VALIDATION_ERROR',
          errors: ['title is required'],
        );

        final result = body.toOrderedJson();

        expect(result.keys.toList(), equals(['message', 'code', 'errors']));
        expect(result['message'], equals('Validation failed.'));
        expect(result['code'], equals('VALIDATION_ERROR'));
        expect(result['errors'], equals(['title is required']));
      });

      test(''
          'Given an error JSON map with runtimeType, '
          'When fromJson is called, '
          'Then parses into ResponseBody.error'
          '', () {
        final json = {
          'runtimeType': 'error',
          'message': 'Note not found.',
          'code': 'RESOURCE_NOT_FOUND',
        };

        final result = ResponseBody.fromJson(json);

        expect(
          result,
          equals(
            const ResponseBody.error(
              message: 'Note not found.',
              code: 'RESOURCE_NOT_FOUND',
            ),
          ),
        );
      });
    });
  });
}
