import 'package:{{backend_name}}/src/shared/converters/date_time_converter.dart';
import 'package:test/test.dart';

void main() {
  group('DateTimeConverter', () {
    const converter = DateTimeConverter();

    test(''
        'Given a DateTime instance, '
        'When fromJson is called, '
        'Then returns the exact DateTime'
        '', () {
      final input = DateTime.utc(2026, 12, 9, 10, 30);

      final result = converter.fromJson(input);

      expect(result, equals(input));
    });

    test(''
        'Given a valid ISO-8601 String, '
        'When fromJson is called, '
        'Then parses into DateTime'
        '', () {
      const input = '2026-12-09T10:30:00.000Z';

      final result = converter.fromJson(input);

      expect(result, equals(DateTime.utc(2026, 12, 9, 10, 30)));
    });

    test(''
        'Given an invalid date String, '
        'When fromJson is called, '
        'Then throws FormatException'
        '', () {
      expect(
        () => converter.fromJson('not-a-valid-date'),
        throwsFormatException,
      );
    });

    test(''
        'Given a DateTime instance, '
        'When toJson is called, '
        'Then returns a UTC ISO-8601 String'
        '', () {
      final input = DateTime.utc(2026, 12, 9, 10, 30);

      final result = converter.toJson(input);

      expect(result, equals('2026-12-09T10:30:00.000Z'));
    });
  });

  group('NullableDateTimeConverter', () {
    const converter = NullableDateTimeConverter();

    test(''
        'Given null input, '
        'When fromJson is called, '
        'Then returns null'
        '', () {
      final result = converter.fromJson(null);

      expect(result, isNull);
    });

    test(''
        'Given a valid ISO-8601 String, '
        'When fromJson is called, '
        'Then parses into DateTime'
        '', () {
      const input = '2026-12-09T10:30:00.000Z';

      final result = converter.fromJson(input);

      expect(result, equals(DateTime.utc(2026, 12, 9, 10, 30)));
    });

    test(''
        'Given a DateTime instance, '
        'When fromJson is called, '
        'Then returns the exact DateTime'
        '', () {
      final input = DateTime.utc(2026, 12, 9, 10, 30);

      final result = converter.fromJson(input);

      expect(result, equals(input));
    });

    test(''
        'Given null DateTime, '
        'When toJson is called, '
        'Then returns null'
        '', () {
      final result = converter.toJson(null);

      expect(result, isNull);
    });

    test(''
        'Given a DateTime instance, '
        'When toJson is called, '
        'Then returns a UTC ISO-8601 String'
        '', () {
      final input = DateTime.utc(2026, 12, 9, 10, 30);

      final result = converter.toJson(input);

      expect(result, equals('2026-12-09T10:30:00.000Z'));
    });
  });
}
