import 'package:bsda_cli/core/constants/default_value.dart';
import 'package:test/test.dart';

void main() {
  group('DefaultValue', () {
    test(''
        'Given supported primitive and collection Dart types, '
        'When fromType is called, '
        'Then returns expected default literal string'
        '', () {
      expect(DefaultValue.fromType('String'), equals("''"));
      expect(DefaultValue.fromType('int'), equals('0'));
      expect(DefaultValue.fromType('double'), equals('0.0'));
      expect(DefaultValue.fromType('bool'), equals('false'));
      expect(DefaultValue.fromType('num'), equals('0'));
      expect(DefaultValue.fromType('Map'), equals('{}'));
    });

    test(''
        'Given an unsupported or custom type name, '
        'When fromType is called, '
        'Then returns empty string fallback'
        '', () {
      expect(DefaultValue.fromType('DateTime'), equals(''));
      expect(DefaultValue.fromType('CustomModel'), equals(''));
    });
  });
}
