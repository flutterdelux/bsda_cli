import '../../core/extensions/crud_param_x.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/crud_param.dart';
import '../text_modifiers/string_extension.dart';

abstract final class RepoMethodTemplate {
  static String build(CrudParam crud, List<PropModel> props) {
    final tableName = crud.tableName;
    final modelPascal = crud.modelPascal;
    final identifier = props.first;
    final keyCamel = identifier.name.camelCase;
    final keySnake = identifier.name.snakeCase;
    final keyPascal = identifier.name.pascalCase;
    final keyType = identifier.type;

    final selectCols = props.map((p) => p.name.snakeCase).join(', ');
    final insertCols = props.map((p) => p.name.snakeCase).join(', ');
    final insertVals = props.map((p) => '@${p.name.camelCase}').join(', ');
    final insertParams = props
        .map((p) => "        '${p.name.camelCase}': item.${p.name.camelCase},")
        .join('\n');

    final updatableProps = props
        .where(
          (p) =>
              p.name.camelCase != keyCamel && p.name.camelCase != 'createdAt',
        )
        .toList();
    final updateSet = updatableProps.isEmpty
        ? '$keySnake = @$keyCamel'
        : updatableProps
              .map((p) => '${p.name.snakeCase} = @${p.name.camelCase}')
              .join(', ');
    final updateParams = [
      "        '$keyCamel': item.$keyCamel,",
      ...updatableProps.map(
        (p) => "        '${p.name.camelCase}': item.${p.name.camelCase},",
      ),
    ].join('\n');

    return '''

  // ==================== $modelPascal Persistence ====================

  Future<List<$modelPascal>> find${modelPascal}List() async {
    final results = await _dbService.pool.execute(
      Sql.named('SELECT $selectCols FROM $tableName'),
    );

    return results.map((row) => $modelPascal.fromJson(row.toColumnMap())).toList();
  }

  Future<$modelPascal?> find${modelPascal}By$keyPascal($keyType $keyCamel) async {
    final results = await _dbService.pool.execute(
      Sql.named(
        'SELECT $selectCols FROM $tableName WHERE $keySnake = @$keyCamel',
      ),
      parameters: {'$keyCamel': $keyCamel},
    );

    if (results.isEmpty) return null;

    return $modelPascal.fromJson(results.first.toColumnMap());
  }

  Future<void> insert$modelPascal($modelPascal item) async {
    await _dbService.pool.execute(
      Sql.named('INSERT INTO $tableName ($insertCols) VALUES ($insertVals)'),
      parameters: {
$insertParams
      },
    );
  }

  Future<bool> update$modelPascal($modelPascal item) async {
    final result = await _dbService.pool.execute(
      Sql.named('UPDATE $tableName SET $updateSet WHERE $keySnake = @$keyCamel'),
      parameters: {
$updateParams
      },
    );

    return result.affectedRows > 0;
  }

  Future<bool> delete${modelPascal}By$keyPascal($keyType $keyCamel) async {
    final result = await _dbService.pool.execute(
      Sql.named('DELETE FROM $tableName WHERE $keySnake = @$keyCamel'),
      parameters: {'$keyCamel': $keyCamel},
    );

    return result.affectedRows > 0;
  }
''';
  }
}
