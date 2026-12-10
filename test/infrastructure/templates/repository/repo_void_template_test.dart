import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/repository/repo_void_template.dart';
import 'package:test/test.dart';

void main() {
  group('RepoVoidTemplate', () {
    test(''
        'Given DELETE sequence with neither model nor reqModel, '
        'When build is called, '
        'Then generates Future<void> DELETE FROM table'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'purge_notes',
        action: HttpAction.delete,
        routePath: '/notes',
        isList: false,
      );

      final result = RepoVoidTemplate.build(seq, true);

      expect(result, contains('Future<void> purgeNotes() async {'));
      expect(result, contains(r"'DELETE FROM ${Note.tableName}'"));
    });

    test(''
        'Given non-DELETE sequence with neither model nor reqModel, '
        'When build is called, '
        'Then throws UnsupportedError'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'invalid_void_get',
        action: HttpAction.get,
        routePath: '/notes',
        isList: false,
      );

      expect(() => RepoVoidTemplate.build(seq, true), throwsUnsupportedError);
    });
  });
}
