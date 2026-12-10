import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/handler/handler_template.dart';
import 'package:test/test.dart';

void main() {
  group('HandlerTemplate', () {
    test(''
        'Given a FeatureParam, '
        'When buildSkeleton is called, '
        'Then generates handler class with service dependency and Router getter'
        '', () {
      const feature = FeatureParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
      );

      final result = HandlerTemplate.buildSkeleton(feature);

      expect(result, contains("import '../services/note_service.dart';"));
      expect(result, contains('class NoteHandler {'));
      expect(result, contains('final NoteService _noteService;'));
      expect(result, contains('Router get router {'));
    });

    test(''
        'Given a SequenceParam and supported methods, '
        'When buildRoute and buildMethodNotAllowedRoute are called, '
        'Then generates router registration and 405 fallback route'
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
      );

      expect(
        HandlerTemplate.buildRoute(seq),
        equals("    router.post('/notes', _createNote);\n"),
      );
      expect(
        HandlerTemplate.buildMethodNotAllowedRoute('/notes', ['GET', 'POST']),
        equals(
          "    router.all('/notes', (_) => ResponseHelper.methodNotAllowedExcept(['GET', 'POST']));",
        ),
      );
    });

    group('buildMethod', () {
      test(''
          'Given an isReturnParam sequence, '
          'When buildMethod is called, '
          'Then parses request input, awaits service, and returns model response'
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

        final result = HandlerTemplate.buildMethod(seq, reqProps: reqProps);

        expect(
          result,
          contains('Future<Response> _createNote(Request request) async {'),
        );
        expect(
          result,
          contains(
            'final result = await _noteService.createNote(noteCreateRequest);',
          ),
        );
        expect(result, contains('return ResponseHelper.created('));
      });

      test(''
          'Given an isReturn sequence, '
          'When buildMethod is called, '
          'Then calls parameterless service method and returns model response'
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

        final result = HandlerTemplate.buildMethod(seq);

        expect(
          result,
          contains('final result = await _noteService.getNoteList();'),
        );
        expect(result, contains('return ResponseHelper.fetched('));
      });

      test(''
          'Given a DELETE isParam sequence without return model, '
          'When buildMethod is called, '
          'Then checks deleted boolean and returns 404 or 204'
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

        final result = HandlerTemplate.buildMethod(seq, reqProps: reqProps);

        expect(
          result,
          contains(
            'final deleted = await _noteService.deleteNote(noteDeleteRequest);',
          ),
        );
        expect(
          result,
          contains("return ResponseHelper.notFound(resource: 'Note');"),
        );
        expect(
          result,
          contains("return ResponseHelper.deleted(resource: 'Note');"),
        );
      });

      test(''
          'Given an isVoid sequence, '
          'When buildMethod is called, '
          'Then awaits service and returns void response'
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

        final result = HandlerTemplate.buildMethod(seq);

        expect(result, contains('await _noteService.purgeNotes();'));
        expect(
          result,
          contains("return ResponseHelper.deleted(resource: 'Note');"),
        );
      });
    });
  });
}
