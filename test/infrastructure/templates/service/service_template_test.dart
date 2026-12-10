import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/service/service_template.dart';
import 'package:test/test.dart';

void main() {
  group('ServiceTemplate', () {
    test(''
        'Given a FeatureParam, '
        'When buildSkeleton is called, '
        'Then generates service class injecting repository dependency'
        '', () {
      const feature = FeatureParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
      );

      final result = ServiceTemplate.buildSkeleton(feature);

      expect(
        result,
        contains("import '../repositories/note_repository.dart';"),
      );
      expect(result, contains('class NoteService {'));
      expect(result, contains('final NoteRepository _noteRepository;'));
      expect(result, contains('const NoteService(this._noteRepository);'));
    });

    group('buildMethod', () {
      test(''
          'Given a POST isReturnParam sequence, '
          'When buildMethod is called, '
          'Then delegates directly without null check'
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

        final result = ServiceTemplate.buildMethod(seq);

        expect(
          result,
          contains(
            'Future<Note> createNote(NoteCreateRequest noteCreateRequest) async {',
          ),
        );
        expect(
          result,
          contains(
            'return await _noteRepository.createNote(noteCreateRequest);',
          ),
        );
        expect(result, isNot(contains('NotFoundException')));
      });

      test(''
          'Given a single GET isReturnParam sequence, '
          'When buildMethod is called, '
          'Then throws NotFoundException when repository returns null'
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

        final result = ServiceTemplate.buildMethod(seq);

        expect(
          result,
          contains(
            'Future<Note> getNoteDetail(NoteDetailRequest noteDetailRequest) async {',
          ),
        );
        expect(
          result,
          contains(
            'final note = await _noteRepository.getNoteDetail(noteDetailRequest);',
          ),
        );
        expect(
          result,
          contains(
            "if (note == null) throw const NotFoundException(resource: 'Note');",
          ),
        );
      });

      test(''
          'Given a list GET isReturn sequence, '
          'When buildMethod is called, '
          'Then returns repository list directly'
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

        final result = ServiceTemplate.buildMethod(seq);

        expect(result, contains('Future<List<Note>> getNoteList() async {'));
        expect(result, contains('return await _noteRepository.getNoteList();'));
      });

      test(''
          'Given a single GET isReturn sequence, '
          'When buildMethod is called, '
          'Then throws NotFoundException when repository returns null'
          '', () {
        const seq = SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'get_latest_note',
          action: HttpAction.get,
          routePath: '/notes/latest',
          isList: false,
          modelName: 'note',
        );

        final result = ServiceTemplate.buildMethod(seq);

        expect(result, contains('Future<Note> getLatestNote() async {'));
        expect(
          result,
          contains(
            "if (note == null) throw const NotFoundException(resource: 'Note');",
          ),
        );
      });

      test(''
          'Given a DELETE isParam sequence, '
          'When buildMethod is called, '
          'Then throws NotFoundException when repository returns false'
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

        final result = ServiceTemplate.buildMethod(seq);

        expect(
          result,
          contains(
            'Future<bool> deleteNote(NoteDeleteRequest noteDeleteRequest) async {',
          ),
        );
        expect(
          result,
          contains(
            "if (!success) throw const NotFoundException(resource: 'Note');",
          ),
        );
        expect(result, contains('return success;'));
      });

      test(''
          'Given a POST isParam sequence without return model, '
          'When buildMethod is called, '
          'Then awaits repository call without returning value'
          '', () {
        const seq = SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'track_note_event',
          action: HttpAction.post,
          routePath: '/notes/events',
          isList: false,
          reqModelName: 'note_event_request',
        );

        final result = ServiceTemplate.buildMethod(seq);

        expect(
          result,
          contains(
            'Future<void> trackNoteEvent(NoteEventRequest noteEventRequest) async {',
          ),
        );
        expect(
          result,
          contains('await _noteRepository.trackNoteEvent(noteEventRequest);'),
        );
      });

      test(''
          'Given an isVoid sequence, '
          'When buildMethod is called, '
          'Then awaits parameterless repository call'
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

        final result = ServiceTemplate.buildMethod(seq);

        expect(result, contains('Future<void> purgeNotes() async {'));
        expect(result, contains('await _noteRepository.purgeNotes();'));
      });
    });
  });
}
