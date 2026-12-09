import 'package:{{backend_name}}/src/shared/converters/double_converter.dart';
import 'package:test/test.dart';

void main() {
  group('DoubleConverter', () {
    const converter = DoubleConverter();

    test(''
        'Given a double value, '
        'When fromJson is called, '
        'Then returns the exact double'
        '', () {
      const input = 15000.75;

      final result = converter.fromJson(input);

      expect(result, equals(15000.75));
    });

    test(''
        'Given an int value, '
        'When fromJson is called, '
        'Then converts to double'
        '', () {
      const input = 15000;

      final result = converter.fromJson(input);

      expect(result, isA<double>());
      expect(result, equals(15000.0));
    });

    test(''
        'Given a numeric String, '
        'When fromJson is called, '
        'Then parses into double'
        '', () {
      const input = '15000.50';

      final result = converter.fromJson(input);

      expect(result, equals(15000.5));
    });

    test(''
        'Given an invalid numeric String, '
        'When fromJson is called, '
        'Then throws FormatException'
        '', () {
      expect(() => converter.fromJson('invalid-number'), throwsFormatException);
    });

    test(''
        'Given a double value, '
        'When toJson is called, '
        'Then returns the same double'
        '', () {
      const input = 99.95;

      final result = converter.toJson(input);

      expect(result, equals(99.95));
    });
  });

  group('NullableDoubleConverter', () {
    const converter = NullableDoubleConverter();

    test(''
        'Given null input, '
        'When fromJson is called, '
        'Then returns null'
        '', () {
      final result = converter.fromJson(null);

      expect(result, isNull);
    });

    test(''
        'Given an int value, '
        'When fromJson is called, '
        'Then converts to double'
        '', () {
      const input = 2500;

      final result = converter.fromJson(input);

      expect(result, equals(2500.0));
    });

    test(''
        'Given a numeric String, '
        'When fromJson is called, '
        'Then parses into double'
        '', () {
      const input = '2500.25';

      final result = converter.fromJson(input);

      expect(result, equals(2500.25));
    });

    test(''
        'Given null double, '
        'When toJson is called, '
        'Then returns null'
        '', () {
      final result = converter.toJson(null);

      expect(result, isNull);
    });

    test(''
        'Given a double value, '
        'When toJson is called, '
        'Then returns the same double'
        '', () {
      const input = 12.5;

      final result = converter.toJson(input);

      expect(result, equals(12.5));
    });
  });
}
