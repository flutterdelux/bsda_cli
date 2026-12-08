import '../../../core/extensions/feature_param_x.dart';
import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/models/prop_model.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/sequence_param.dart';
import 'repo_param_template.dart';
import 'repo_return_param_template.dart';
import 'repo_return_template.dart';
import 'repo_void_template.dart';

abstract final class RepoTemplate {
  static String buildSkeleton(FeatureParam feature) {
    return '''
import 'package:postgres/postgres.dart';

import '../../../shared/databases/database_client.dart';

class ${feature.repositoryClass} {
  final DatabaseClient _dbClient;

  const ${feature.repositoryClass}(this._dbClient);
}
''';
  }

  static String buildMethod({
    required SequenceParam seq,
    List<PropModel> modelProps = const [],
    List<PropModel> reqProps = const [],
    required bool hasTableName,
  }) {
    if (seq.isReturnParam) {
      return RepoReturnParamTemplate.build(
        seq,
        modelProps,
        reqProps,
        hasTableName,
      );
    }
    if (seq.isReturn) {
      return RepoReturnTemplate.build(seq, modelProps, hasTableName);
    }
    if (seq.isParam) {
      return RepoParamTemplate.build(seq, modelProps, reqProps, hasTableName);
    }
    return RepoVoidTemplate.build(seq, hasTableName);
  }
}
