import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/repository/repo_param_template.dart';
import 'package:test/test.dart';

void main() {
  group('RepoParamTemplate', () {
    test(''
        'Given DELETE sequence with reqModel and no return model, '
        'When build is called, '
        'Then generates Future<bool> DELETE checking result.affectedRows > 0'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'delete_note',
        action: HttpAction.delete,
        routePath: '/notes/<id>',
        isList: false,
        reqModelName: 'note_delete_request',
      );
      const reqProps = [PropModel(type: 'int', name: 'id', defaultValue: '')];

      final result = RepoParamTemplate.build(seq, const [], reqProps, true);

      expect(
        result,
        contains(
          'Future<bool> deleteNote(NoteDeleteRequest noteDeleteRequest) async {',
        ),
      );
      expect(result, contains(r"'DELETE FROM ${Note.tableName} '"));
      expect(result, contains('return result.affectedRows > 0;'));
    });

    test(''
        'Given POST sequence with reqModel and no return model, '
        'When build is called, '
        'Then generates Future<void> INSERT without RETURNING *'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'create_note_void',
        action: HttpAction.post,
        routePath: '/notes',
        isList: false,
        reqModelName: 'note_create_request',
      );
      const reqProps = [
        PropModel(type: 'String', name: 'title', defaultValue: ''),
      ];

      final result = RepoParamTemplate.build(seq, const [], reqProps, true);

      expect(
        result,
        contains(
          'Future<void> createNoteVoid(NoteCreateRequest noteCreateRequest) async {',
        ),
      );
      expect(result, contains(r"'INSERT INTO ${Note.tableName} '"));
      expect(result, isNot(contains('RETURNING *')));
    });
  });
}
