import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/models/prop_model.dart';
import '../../../domain/params/sequence_param.dart';
import '../../text_modifiers/string_extension.dart';
import '../prop_helper_template.dart';

abstract final class RepoSqlHelper {
  static String _targetModelPascal(SequenceParam seq) =>
      seq.modelPascal ?? seq.featureName.pascalCase;

  /// Returns '${Note.tableName}' if hasTableName is true, or 'note' otherwise
  static String tableExpr(SequenceParam seq, {required bool hasTableName}) {
    if (!hasTableName) return seq.featureName;
    return '\${${_targetModelPascal(seq)}.tableName}';
  }

  /// Returns '${Note.colTitle}' if hasTableName is true, or 'title' otherwise
  static String colExpr(
    SequenceParam seq,
    String snakeColumn, {
    required bool hasTableName,
  }) {
    if (!hasTableName) return snakeColumn;
    return '\${${_targetModelPascal(seq)}.col${snakeColumn.pascalCase}}';
  }

  /// Returns 'Note.colTitle' if hasTableName is true, or "'title'" otherwise
  static String paramKeyExpr(
    SequenceParam seq,
    String snakeColumn, {
    required bool hasTableName,
  }) {
    if (!hasTableName) return "'$snakeColumn'";
    return '${_targetModelPascal(seq)}.col${snakeColumn.pascalCase}';
  }

  static String formatClauses(List<String> clauses) =>
      clauses.map((e) => "        '$e'").join('\n');

  static String _buildWhereClause(
    SequenceParam seq,
    List<PropModel> reqProps, {
    required bool hasTableName,
  }) => reqProps
      .map((p) {
        final col = colExpr(seq, p.name, hasTableName: hasTableName);
        return '$col = @$col';
      })
      .join(' AND ');

  static String _buildParamEntries(
    SequenceParam seq,
    List<PropModel> reqProps, {
    required bool hasTableName,
  }) => reqProps
      .map((p) {
        final key = paramKeyExpr(seq, p.name, hasTableName: hasTableName);
        return '        $key: ${seq.reqCamel}.${p.name.camelCase},';
      })
      .join('\n');

  static bool _isAutoInsertTimestamp(PropModel prop) {
    if (prop.type.endsWith('?')) return false;
    return prop.name == 'created_at' ||
        prop.name == 'updated_at' ||
        prop.type == 'DateTime';
  }

  static bool _isAutoUpdateTimestamp(PropModel prop) {
    return prop.name == 'updated_at' || prop.name == 'modified_at';
  }

  static String _buildTimestampPreamble(bool hasTimestamp) => hasTimestamp
      ? 'final now = DateTime.now().toUtc().toIso8601String();\n\n    '
      : '';

  // ==================== 1. SELECT PARTS ====================
  static ({String table, String cols, String where, String params})
  buildSelectParts(
    SequenceParam seq,
    List<PropModel> modelProps, {
    List<PropModel> reqProps = const [],
    required bool hasTableName,
  }) {
    final table = tableExpr(seq, hasTableName: hasTableName);
    final cols = modelProps.isEmpty
        ? '*'
        : modelProps
              .map((p) => colExpr(seq, p.name, hasTableName: hasTableName))
              .join(', ');
    final where = _buildWhereClause(seq, reqProps, hasTableName: hasTableName);
    final params = _buildParamEntries(
      seq,
      reqProps,
      hasTableName: hasTableName,
    );

    return (table: table, cols: cols, where: where, params: params);
  }

  // ==================== 2. INSERT PARTS ====================
  static ({
    String preamble,
    String table,
    String cols,
    String vals,
    String params,
  })
  buildInsertParts(
    SequenceParam seq,
    List<PropModel> modelProps,
    List<PropModel> reqProps, {
    required bool hasTableName,
  }) {
    final table = tableExpr(seq, hasTableName: hasTableName);
    final reqNames = reqProps.map((p) => p.name).toSet();
    final autoProps = modelProps.where((p) {
      if (reqNames.contains(p.name)) return false;
      return _isAutoInsertTimestamp(p) ||
          PropHelperTemplate.isUuidIdentifier(p);
    }).toList();

    final hasTimestamp = autoProps.any(_isAutoInsertTimestamp);
    final preamble = _buildTimestampPreamble(hasTimestamp);

    final allInsertProps = [...reqProps, ...autoProps];

    final cols = allInsertProps
        .map((p) => colExpr(seq, p.name, hasTableName: hasTableName))
        .join(', ');

    final vals = allInsertProps
        .map((p) => '@${colExpr(seq, p.name, hasTableName: hasTableName)}')
        .join(', ');

    final params = [
      ...reqProps.map((p) {
        final key = paramKeyExpr(seq, p.name, hasTableName: hasTableName);
        return '        $key: ${seq.reqCamel}.${p.name.camelCase},';
      }),
      ...autoProps.map((p) {
        final key = paramKeyExpr(seq, p.name, hasTableName: hasTableName);
        final expression = PropHelperTemplate.isUuidIdentifier(p)
            ? 'const Uuid().v4()'
            : 'now';
        return '        $key: $expression,';
      }),
    ].join('\n');

    return (
      preamble: preamble,
      table: table,
      cols: cols,
      vals: vals,
      params: params,
    );
  }

  // ==================== 3. UPDATE PARTS ====================
  static ({
    String preamble,
    String table,
    String setClause,
    String keyCol,
    String params,
  })
  buildUpdateParts(
    SequenceParam seq,
    List<PropModel> modelProps,
    List<PropModel> reqProps, {
    required bool hasTableName,
  }) {
    final table = tableExpr(seq, hasTableName: hasTableName);
    final keyProp = reqProps.isNotEmpty
        ? reqProps.first
        : const PropModel(name: 'id', type: 'int', defaultValue: '');
    final keyCol = colExpr(seq, keyProp.name, hasTableName: hasTableName);

    final reqNames = reqProps.map((p) => p.name).toSet();
    final autoUpdateProps = modelProps
        .where((p) => !reqNames.contains(p.name) && _isAutoUpdateTimestamp(p))
        .toList();

    final preamble = _buildTimestampPreamble(autoUpdateProps.isNotEmpty);

    final setProps = reqProps.where((p) => p.name != keyProp.name).toList();
    final setParts = [
      ...setProps.map((p) {
        final col = colExpr(seq, p.name, hasTableName: hasTableName);
        final param = '@$col';
        return p.type.endsWith('?')
            ? '$col = COALESCE($param, $col)'
            : '$col = $param';
      }),
      ...autoUpdateProps.map((p) {
        final col = colExpr(seq, p.name, hasTableName: hasTableName);
        return '$col = @$col';
      }),
    ];
    final setClause = setParts.isEmpty
        ? '$keyCol = @$keyCol'
        : setParts.join(', ');

    final params = [
      ...reqProps.map((p) {
        final key = paramKeyExpr(seq, p.name, hasTableName: hasTableName);
        return '        $key: ${seq.reqCamel}.${p.name.camelCase},';
      }),
      ...autoUpdateProps.map((p) {
        final key = paramKeyExpr(seq, p.name, hasTableName: hasTableName);
        return '        $key: now,';
      }),
    ].join('\n');

    return (
      preamble: preamble,
      table: table,
      setClause: setClause,
      keyCol: keyCol,
      params: params,
    );
  }

  // ==================== 4. DELETE PARTS ====================
  static ({String table, String where, String params}) buildDeleteParts(
    SequenceParam seq, {
    List<PropModel> reqProps = const [],
    required bool hasTableName,
  }) {
    final table = tableExpr(seq, hasTableName: hasTableName);
    final where = _buildWhereClause(seq, reqProps, hasTableName: hasTableName);
    final params = _buildParamEntries(
      seq,
      reqProps,
      hasTableName: hasTableName,
    );

    return (table: table, where: where, params: params);
  }

  static String buildReturnMapper(SequenceParam seq, {bool canBeNull = true}) {
    if (seq.isList) {
      return '''
    return result
        .map((row) => ${seq.modelPascal}.fromJson(row.toColumnMap()))
        .toList();
''';
    }

    if (!canBeNull) {
      return '''
    return ${seq.modelPascal}.fromJson(result.first.toColumnMap());
''';
    }

    return '''
    if (result.isEmpty) return null;

    return ${seq.modelPascal}.fromJson(result.first.toColumnMap());
''';
  }
}
