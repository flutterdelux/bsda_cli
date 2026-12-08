import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/enums/http_action.dart';
import '../../../domain/models/prop_model.dart';
import '../../../domain/params/sequence_param.dart';
import 'repo_sql_helper.dart';

abstract final class RepoReturnTemplate {
  static String build(
    SequenceParam seq,
    List<PropModel> modelProps,
    bool hasTableName,
  ) {
    final body = switch (seq.action) {
      HttpAction.get => _select(seq, modelProps, hasTableName),
      _ => throw UnsupportedError(
        'Action "${seq.action.value}" with a return model and no input parameter is only supported for get.',
      ),
    };

    return '''
  ${seq.returnType} ${seq.methodCamel}() async {
    ${body.trim()}
  }
''';
  }

  static String _select(
    SequenceParam seq,
    List<PropModel> modelProps,
    bool hasTableName,
  ) {
    final (:table, :cols, :where, :params) = RepoSqlHelper.buildSelectParts(
      seq,
      modelProps,
      hasTableName: hasTableName,
    );
    final clauses = ['SELECT ', '$cols ', 'FROM $table'];

    return '''
    final result = await _dbClient.pool.execute(
      Sql.named(
        ${RepoSqlHelper.formatClauses(clauses)},
      ),
    );

    ${RepoSqlHelper.buildReturnMapper(seq).trim()}
''';
  }
}
