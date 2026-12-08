import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/enums/http_action.dart';
import '../../../domain/models/prop_model.dart';
import '../../../domain/params/sequence_param.dart';
import 'repo_sql_helper.dart';

abstract final class RepoParamTemplate {
  static String build(
    SequenceParam seq,
    List<PropModel> modelProps,
    List<PropModel> reqProps,
    bool hasTableName,
  ) {
    final isDelete = seq.action == HttpAction.delete;

    final body = switch (seq.action) {
      HttpAction.get => _select(seq, modelProps, reqProps, hasTableName),
      HttpAction.post => _insert(seq, modelProps, reqProps, hasTableName),
      HttpAction.put ||
      HttpAction.patch => _update(seq, modelProps, reqProps, hasTableName),
      HttpAction.delete => _delete(seq, reqProps, hasTableName),
    };

    final returnType = isDelete ? 'Future<bool>' : 'Future<void>';

    return '''
  $returnType ${seq.methodCamel}(${seq.paramSignature}) async {
    ${body.trim()}
  }
''';
  }

  static String _select(
    SequenceParam seq,
    List<PropModel> modelProps,
    List<PropModel> reqProps,
    bool hasTableName,
  ) {
    final (:table, :cols, :where, :params) = RepoSqlHelper.buildSelectParts(
      seq,
      modelProps,
      reqProps: reqProps,
      hasTableName: hasTableName,
    );
    final clauses = ['SELECT ', '$cols ', 'FROM $table ', 'WHERE ', where];

    return '''
    await _dbClient.pool.execute(
      Sql.named(
        ${RepoSqlHelper.formatClauses(clauses)},
      ),
      parameters: {
        ${params.trim()}
      },
    );
''';
  }

  static String _insert(
    SequenceParam seq,
    List<PropModel> modelProps,
    List<PropModel> reqProps,
    bool hasTableName,
  ) {
    final (
      :preamble,
      :table,
      :cols,
      :vals,
      :params,
    ) = RepoSqlHelper.buildInsertParts(
      seq,
      modelProps,
      reqProps,
      hasTableName: hasTableName,
    );
    final clauses = ['INSERT INTO $table ', '($cols) ', 'VALUES ', '($vals)'];

    return '''
    ${preamble.trim()}
    await _dbClient.pool.execute(
      Sql.named(
        ${RepoSqlHelper.formatClauses(clauses)},
      ),
      parameters: {
        ${params.trim()}
      },
    );
''';
  }

  static String _update(
    SequenceParam seq,
    List<PropModel> modelProps,
    List<PropModel> reqProps,
    bool hasTableName,
  ) {
    final (
      :preamble,
      :table,
      :setClause,
      :keyCol,
      :params,
    ) = RepoSqlHelper.buildUpdateParts(
      seq,
      modelProps,
      reqProps,
      hasTableName: hasTableName,
    );
    final clauses = [
      'UPDATE $table ',
      'SET ',
      '$setClause ',
      'WHERE ',
      '$keyCol = @$keyCol',
    ];

    return '''
    ${preamble.trim()}
    await _dbClient.pool.execute(
      Sql.named(
        ${RepoSqlHelper.formatClauses(clauses)},
      ),
      parameters: {
        ${params.trim()}
      },
    );
''';
  }

  static String _delete(
    SequenceParam seq,
    List<PropModel> reqProps,
    bool hasTableName,
  ) {
    final (:table, :where, :params) = RepoSqlHelper.buildDeleteParts(
      seq,
      reqProps: reqProps,
      hasTableName: hasTableName,
    );
    final clauses = ['DELETE FROM $table ', 'WHERE ', where];

    return '''
    final result = await _dbClient.pool.execute(
      Sql.named(
        ${RepoSqlHelper.formatClauses(clauses)},
      ),
      parameters: {
        ${params.trim()}
      },
    );

    return result.affectedRows > 0;
''';
  }
}
