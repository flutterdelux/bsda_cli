import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/enums/http_action.dart';
import '../../../domain/params/sequence_param.dart';
import 'repo_sql_helper.dart';

abstract final class RepoVoidTemplate {
  static String build(SequenceParam seq, bool hasTableName) {
    final body = switch (seq.action) {
      HttpAction.delete => _delete(seq, hasTableName),
      _ => throw UnsupportedError(
        'Action "${seq.action.value}" with neither input parameters nor a return model is only supported for delete.',
      ),
    };

    return '''
  Future<void> ${seq.methodCamel}() async {
    ${body.trim()}
  }
''';
  }

  static String _delete(SequenceParam seq, bool hasTableName) {
    final (:table, :where, :params) = RepoSqlHelper.buildDeleteParts(
      seq,
      hasTableName: hasTableName,
    );
    final clauses = ['DELETE FROM $table'];

    return '''
    await _dbClient.pool.execute(
      Sql.named(
        ${RepoSqlHelper.formatClauses(clauses)},
      ),
    );
''';
  }
}
