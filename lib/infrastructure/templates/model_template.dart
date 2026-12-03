import '../../domain/models/prop_model.dart';
import '../../domain/params/model_param.dart';
import '../text_modifiers/string_extension.dart';

abstract final class ModelTemplate {
  static String build(ModelParam model) {
    final nameSnake = model.modelName;
    final namePascal = nameSnake.pascalCase;
    final props = model.props;

    return '''
import 'package:freezed_annotation/freezed_annotation.dart';

part '$nameSnake.freezed.dart';
part '$nameSnake.g.dart';

@freezed
abstract class $namePascal with _\$$namePascal {
  const factory $namePascal({
${props.map((e) => _propDefinition(e)).join('\n')}
  }) = _$namePascal;

  factory $namePascal.fromJson(Map<String, dynamic> json) =>
      _\$${namePascal}FromJson(json);
}
''';
  }
}

String _propDefinition(PropModel prop) {
  final isNullable = prop.type.endsWith('?');
  final hasDefault = prop.defaultValue.isNotEmpty;
  final isRequired = !isNullable && !hasDefault;

  return [
    '   ',
    if (hasDefault) '@Default(${prop.defaultValue})',
    if (isRequired) 'required',
    prop.type,
    '${prop.name.camelCase},',
  ].join(' ');
}
