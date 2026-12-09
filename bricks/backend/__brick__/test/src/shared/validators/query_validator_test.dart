import 'package:{{backend_name}}/src/shared/validators/query_validator.dart';
import 'package:test/test.dart';

void main() {
  group('QueryValidator', () {
    final rules = <String, QueryParameterRule>{
      'page': (
        parser: int.tryParse,
        expectedValueDescription: 'a valid integer',
      ),
      'limit': (
        parser: int.tryParse,
        expectedValueDescription: 'a valid integer',
      ),
    };

    test(''
        'Given valid query parameters, '
        'When parseQueryParameters is called, '
        'Then returns parsed values and no errors'
        '', () {
      final result = QueryValidator.parseQueryParameters(
        queryParams: {'page': '2', 'limit': '20'},
        rules: rules,
      );

      expect(result.errors, isEmpty);
      expect(result.values, equals({'page': 2, 'limit': 20}));
    });

    test(''
        'Given omitted optional query parameters, '
        'When parseQueryParameters is called, '
        'Then skips missing keys without errors'
        '', () {
      final result = QueryValidator.parseQueryParameters(
        queryParams: {'page': '1'},
        rules: rules,
      );

      expect(result.errors, isEmpty);
      expect(result.values, equals({'page': 1}));
    });

    test(''
        'Given an unparseable query parameter value, '
        'When parseQueryParameters is called, '
        'Then collects descriptive error message'
        '', () {
      final result = QueryValidator.parseQueryParameters(
        queryParams: {'page': 'abc', 'limit': '10'},
        rules: rules,
      );

      expect(result.values, equals({'limit': 10}));
      expect(
        result.errors,
        equals(['Query parameter page must be a valid integer.']),
      );
    });
  });
}
