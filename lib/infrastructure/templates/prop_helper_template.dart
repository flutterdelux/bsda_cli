import '../../domain/models/prop_model.dart';
import '../text_modifiers/string_extension.dart';

abstract final class PropHelperTemplate {
  static bool isUuidIdentifier(PropModel prop) {
    if (prop.type != 'String') return false;
    final snake = prop.name.snakeCase;
    return snake == 'id' || snake.endsWith('_id') || snake.startsWith('id_');
  }
}
