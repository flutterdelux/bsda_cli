import '../../core/extensions/crud_param_x.dart';
import '../../core/extensions/feature_param_x.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/crud_param.dart';
import '../text_modifiers/string_extension.dart';
import 'prop_helper_template.dart';

abstract final class ServiceMethodTemplate {
  static String build(CrudParam crud, List<PropModel> props) {
    final modelPascal = crud.modelPascal;
    final modelCamel = crud.modelName.camelCase;
    final repoObj = crud.repositoryObject;
    final identifier = props.first;
    final keyCamel = identifier.name.camelCase;
    final keyPascal = identifier.name.pascalCase;
    final keyType = identifier.type;

    final useUuid = PropHelperTemplate.isUuidIdentifier(identifier);
    final hasCreatedAt = props.any((p) => p.name == 'created_at');
    final hasUpdatedAt = props.any((p) => p.name == 'updated_at');

    final createOverrides = [
      if (useUuid) '$keyCamel: const Uuid().v4(),',
      if (hasCreatedAt) 'createdAt: DateTime.now(),',
      if (hasUpdatedAt) 'updatedAt: DateTime.now(),',
    ];

    final createItemStatement = createOverrides.isEmpty
        ? 'final new$modelPascal = $modelCamel;'
        : '''final new$modelPascal = $modelCamel.copyWith(
      ${createOverrides.join('\n      ')}
    );''';

    final updateItemStatement = hasUpdatedAt
        ? 'final updated$modelPascal = $modelCamel.copyWith(updatedAt: DateTime.now());'
        : 'final updated$modelPascal = $modelCamel;';

    return '''

  // ==================== $modelPascal Use Cases ====================

  Future<List<$modelPascal>> get${modelPascal}List() async {
    return await _$repoObj.find${modelPascal}List();
  }

  Future<$modelPascal?> get${modelPascal}Detail($keyType $keyCamel) async {
    return await _$repoObj.find${modelPascal}By$keyPascal($keyCamel);
  }

  Future<$modelPascal> create$modelPascal($modelPascal $modelCamel) async {
    $createItemStatement

    await _$repoObj.insert$modelPascal(new$modelPascal);
    return new$modelPascal;
  }

  Future<$modelPascal?> update$modelPascal($modelPascal $modelCamel) async {
    final existing = await _$repoObj.find${modelPascal}By$keyPascal($modelCamel.$keyCamel);
    if (existing == null) return null;

    $updateItemStatement
    final success = await _$repoObj.update$modelPascal(updated$modelPascal);
    return success ? updated$modelPascal : null;
  }

  Future<bool> delete$modelPascal($keyType $keyCamel) async {
    return await _$repoObj.delete${modelPascal}By$keyPascal($keyCamel);
  }
''';
  }
}
