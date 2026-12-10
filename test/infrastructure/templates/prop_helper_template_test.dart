import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/infrastructure/templates/prop_helper_template.dart';
import 'package:test/test.dart';

void main() {
  group('PropHelperTemplate', () {
    test(''
        'Given String properties named id, user_id, or id_card, '
        'When isUuidIdentifier is called, '
        'Then returns true'
        '', () {
      expect(
        PropHelperTemplate.isUuidIdentifier(
          const PropModel(type: 'String', name: 'id', defaultValue: ''),
        ),
        isTrue,
      );
      expect(
        PropHelperTemplate.isUuidIdentifier(
          const PropModel(type: 'String', name: 'user_id', defaultValue: ''),
        ),
        isTrue,
      );
      expect(
        PropHelperTemplate.isUuidIdentifier(
          const PropModel(type: 'String', name: 'id_token', defaultValue: ''),
        ),
        isTrue,
      );
    });

    test(''
        'Given non-String id or regular String property, '
        'When isUuidIdentifier is called, '
        'Then returns false'
        '', () {
      expect(
        PropHelperTemplate.isUuidIdentifier(
          const PropModel(type: 'int', name: 'id', defaultValue: ''),
        ),
        isFalse,
      );
      expect(
        PropHelperTemplate.isUuidIdentifier(
          const PropModel(type: 'String', name: 'title', defaultValue: ''),
        ),
        isFalse,
      );
    });
  });
}
