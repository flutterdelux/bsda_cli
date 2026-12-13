import 'package:path/path.dart' as p;

import '../../core/extensions/backend_param_x.dart';
import '../../core/extensions/feature_param_x.dart';
import '../../core/extensions/prop_model_x.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/model_param.dart';
import '../text_modifiers/string_extension.dart';

abstract final class ModelTemplate {
  static String build(ModelParam model) {
    final nameSnake = model.modelName;
    final namePascal = nameSnake.pascalCase;
    final props = model.props;

    final hasDateTime = props.any((prop) => prop.hasDateTime);
    final hasDouble = props.any((prop) => prop.hasDouble);
    final hasUserRole = props.any((prop) => prop.hasUserRole);

    final converterImports = <String>[
      if (hasDateTime)
        "import '${p.relative(model.dateTimeConverterPath, from: model.modelsPath)}';",
      if (hasDouble)
        "import '${p.relative(model.doubleConverterPath, from: model.modelsPath)}';",
      if (hasUserRole) ...[
        "import '${p.relative(model.userRoleConverterPath, from: model.modelsPath)}';",
        "import '${p.relative(model.userRolePath, from: model.modelsPath)}';",
      ],
    ];

    final importsBlock = converterImports.isEmpty
        ? ''
        : '\n${converterImports.join('\n')}\n';

    final tableConstants = model.tableName == null
        ? ''
        : '''
  /// `${model.tableName}`
  static const tableName = '${model.tableName}';
  ${props.map((p) => "  static const col${p.name.pascalCase} = '${p.name}';").join('\n').trim()}

''';

    return '''
import 'package:freezed_annotation/freezed_annotation.dart';
$importsBlock
part '$nameSnake.freezed.dart';
part '$nameSnake.g.dart';

@freezed
abstract class $namePascal with _\$$namePascal {
  ${tableConstants.trim()}
  const factory $namePascal({
    ${props.map((e) => _propDefinition(e)).join('\n').trim()}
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

  final converterAnnotation = switch (prop.type) {
    'DateTime' => '@DateTimeConverter()',
    'DateTime?' => '@NullableDateTimeConverter()',
    'double' => '@DoubleConverter()',
    'double?' => '@NullableDoubleConverter()',
    'UserRole' => '@UserRoleConverter()',
    'UserRole?' => '@NullableUserRoleConverter()',
    _ => null,
  };

  return [
    '   ',
    ?converterAnnotation,
    if (hasDefault) '@Default(${prop.defaultValue})',
    if (isRequired) 'required',
    prop.type,
    '${prop.name.camelCase},',
  ].join(' ');
}
