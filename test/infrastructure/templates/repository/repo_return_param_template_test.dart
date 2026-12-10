import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/repository/repo_return_param_template.dart';
import 'package:test/test.dart';

void main() {
  const modelProps = [
    PropModel(type: 'int', name: 'id', defaultValue: ''),
    PropModel(type: 'String', name: 'title', defaultValue: ''),
    PropModel(type: 'DateTime', name: 'created_at', defaultValue: ''),
    PropModel(type: 'DateTime', name: 'updated_at', defaultValue: ''),
  ];

  group('RepoReturnParamTemplate', () {
    test(''
        'Given single GET sequence with model and reqModel, '
        'When build is called, '
        'Then generates nullable Future<Model?> SELECT query with WHERE'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'get_note_detail',
        action: HttpAction.get,
        routePath: '/notes/<id>',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_detail_request',
      );
      const reqProps = [PropModel(type: 'int', name: 'id', defaultValue: '')];

      final result = RepoReturnParamTemplate.build(
        seq,
        modelProps,
        reqProps,
        true,
      );

      expect(
        result,
        contains(
          'Future<Note?> getNoteDetail(NoteDetailRequest noteDetailRequest) async {',
        ),
      );
      expect(result, contains(r"'FROM ${Note.tableName} '"));
      expect(result, contains(r"'${Note.colId} = @${Note.colId}'"));
    });

    test(''
        'Given POST sequence with model and reqModel, '
        'When build is called, '
        'Then generates non-nullable Future<Model> INSERT RETURNING * with now preamble'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'create_note',
        action: HttpAction.post,
        routePath: '/notes',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_create_request',
      );
      const reqProps = [
        PropModel(type: 'String', name: 'title', defaultValue: ''),
      ];

      final result = RepoReturnParamTemplate.build(
        seq,
        modelProps,
        reqProps,
        true,
      );

      expect(
        result,
        contains(
          'Future<Note> createNote(NoteCreateRequest noteCreateRequest) async {',
        ),
      );
      expect(
        result,
        contains('final now = DateTime.now().toUtc().toIso8601String();'),
      );
      expect(result, contains(r"'INSERT INTO ${Note.tableName} '"));
      expect(result, contains("'RETURNING *'"));
    });

    test(''
        'Given PUT sequence with model and reqModel, '
        'When build is called, '
        'Then generates nullable Future<Model?> UPDATE RETURNING *'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'update_note',
        action: HttpAction.put,
        routePath: '/notes/<id>',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_update_request',
      );
      const reqProps = [
        PropModel(type: 'int', name: 'id', defaultValue: ''),
        PropModel(type: 'String', name: 'title', defaultValue: ''),
      ];

      final result = RepoReturnParamTemplate.build(
        seq,
        modelProps,
        reqProps,
        true,
      );

      expect(
        result,
        contains(
          'Future<Note?> updateNote(NoteUpdateRequest noteUpdateRequest) async {',
        ),
      );
      expect(result, contains(r"'UPDATE ${Note.tableName} '"));
      expect(result, contains("'RETURNING *'"));
    });

    test(''
        'Given DELETE sequence with model and reqModel, '
        'When build is called, '
        'Then generates nullable Future<Model?> DELETE RETURNING *'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'delete_note_returning',
        action: HttpAction.delete,
        routePath: '/notes/<id>',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_delete_request',
      );
      const reqProps = [PropModel(type: 'int', name: 'id', defaultValue: '')];

      final result = RepoReturnParamTemplate.build(
        seq,
        modelProps,
        reqProps,
        true,
      );

      expect(
        result,
        contains(
          'Future<Note?> deleteNoteReturning(NoteDeleteRequest noteDeleteRequest) async {',
        ),
      );
      expect(result, contains(r"'DELETE FROM ${Note.tableName} '"));
      expect(result, contains("' RETURNING *'"));
    });
  });
}
