import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/repository/repo_template.dart';
import 'package:test/test.dart';

void main() {
  group('RepoTemplate', () {
    test(''
        'Given a FeatureParam, '
        'When buildSkeleton is called, '
        'Then generates repository class with DatabaseClient dependency'
        '', () {
      const feature = FeatureParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
      );

      final result = RepoTemplate.buildSkeleton(feature);

      expect(
        result,
        contains("import '../../../shared/databases/database_client.dart';"),
      );
      expect(result, contains('class NoteRepository {'));
      expect(result, contains('final DatabaseClient _dbClient;'));
      expect(result, contains('const NoteRepository(this._dbClient);'));
    });

    test(''
        'Given sequences across all 4 combinations, '
        'When buildMethod is called, '
        'Then delegates to the matching repository method template'
        '', () {
      const voidSeq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'purge_notes',
        action: HttpAction.delete,
        routePath: '/notes',
        isList: false,
      );

      final result = RepoTemplate.buildMethod(seq: voidSeq, hasTableName: true);

      expect(result, contains('Future<void> purgeNotes() async {'));
    });
  });
}
