import 'package:bsda_cli/presentation/resolvers/prop_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('PropResolver', () {
    test(''
        'Given valid delimiter strings with and without default values, '
        'When fromDelimiter and resolve are called, '
        'Then parses type, snake_case name, and defaultValue'
        '', () {
      final parsedNoDefault = PropResolver.fromDelimiter('String:title');
      final prop1 = PropResolver.resolve(data: parsedNoDefault);
      expect(prop1.type, equals('String'));
      expect(prop1.name, equals('title'));
      expect(prop1.defaultValue, isEmpty);

      final parsedWithDefault = PropResolver.fromDelimiter(
        'bool:is_pinned:false',
      );
      final prop2 = PropResolver.resolve(data: parsedWithDefault);
      expect(prop2.type, equals('bool'));
      expect(prop2.name, equals('is_pinned'));
      expect(prop2.defaultValue, equals('false'));
    });

    test(''
        'Given empty delimiter string, missing name part, or non-snake_case property name, '
        'When fromDelimiter or resolve is called, '
        'Then throws FormatException'
        '', () {
      expect(() => PropResolver.fromDelimiter('   '), throwsFormatException);
      expect(
        () => PropResolver.resolve(
          data: PropResolver.fromDelimiter('invalid_single_part'),
        ),
        throwsFormatException,
      );
      expect(
        () => PropResolver.resolve(
          data: {
            PropResolverKeys.type: 'String',
            PropResolverKeys.name: 'camelCaseField',
          },
        ),
        throwsFormatException,
      );
    });
  });
}
