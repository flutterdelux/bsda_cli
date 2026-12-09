import 'package:{{backend_name}}/src/shared/models/pagination_meta.dart';
import 'package:test/test.dart';

void main() {
  group('PaginationMeta', () {
    test(''
        'Given a valid snake_case JSON map, '
        'When fromJson is called, '
        'Then parses into PaginationMeta instance'
        '', () {
      final json = {
        'page': 2,
        'page_size': 15,
        'total_items': 45,
        'total_pages': 3,
      };

      final result = PaginationMeta.fromJson(json);

      expect(result.page, equals(2));
      expect(result.pageSize, equals(15));
      expect(result.totalItems, equals(45));
      expect(result.totalPages, equals(3));
    });

    test(''
        'Given a PaginationMeta instance, '
        'When toJson is called, '
        'Then serializes into snake_case JSON map'
        '', () {
      const meta = PaginationMeta(
        page: 1,
        pageSize: 10,
        totalItems: 25,
        totalPages: 3,
      );

      final result = meta.toJson();

      expect(
        result,
        equals({
          'page': 1,
          'page_size': 10,
          'total_items': 25,
          'total_pages': 3,
        }),
      );
    });
  });
}
