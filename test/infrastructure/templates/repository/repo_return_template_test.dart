import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/repository/repo_return_template.dart';
import 'package:test/test.dart';

void main() {
  group('RepoReturnTemplate', () {
    test(''
        'Given GET list sequence with model and no reqModel, '
        'When build is called, '
        'Then generates Future<List<Model>> SELECT query'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'get_note_list',
        action: HttpAction.get,
        routePath: '/notes',
        isList: true,
        modelName: 'note',
      );
      const modelProps = [
        PropModel(type: 'int', name: 'id', defaultValue: ''),
        PropModel(type: 'String', name: 'title', defaultValue: ''),
      ];

      final result = RepoReturnTemplate.build(seq, modelProps, true);

      expect(result, contains('Future<List<Note>> getNoteList() async {'));
      expect(result, contains(r"'${Note.colId}, ${Note.colTitle} '"));
      expect(result, contains(r"'FROM ${Note.tableName}'"));
    });

    test(''
        'Given non-GET sequence without reqModel, '
        'When build is called, '
        'Then throws UnsupportedError'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'delete_all_notes',
        action: HttpAction.delete,
        routePath: '/notes',
        isList: false,
        modelName: 'note',
      );

      expect(
        () => RepoReturnTemplate.build(seq, const [], true),
        throwsUnsupportedError,
      );
    });
  });
}
