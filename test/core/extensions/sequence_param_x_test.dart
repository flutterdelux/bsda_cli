import 'package:bsda_cli/core/extensions/sequence_param_x.dart';
import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:test/test.dart';

void main() {
  group('SequenceParamX', () {
    test(''
        'Given a list GET sequence with model and without reqModel, '
        'When SequenceParamX getters are accessed, '
        'Then resolves isReturn, Future<List<Model>>, and empty paramSignature'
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

      expect(seq.methodCamel, equals('getNoteList'));
      expect(seq.handlerMethodName, equals('_getNoteList'));
      expect(seq.hasModel, isTrue);
      expect(seq.hasReq, isFalse);
      expect(seq.isReturn, isTrue);
      expect(seq.isReturnParam, isFalse);
      expect(seq.isParam, isFalse);
      expect(seq.isVoid, isFalse);
      expect(seq.returnType, equals('Future<List<Note>>'));
      expect(seq.paramSignature, isEmpty);
      expect(seq.paramArg, isEmpty);
      expect(seq.pathParams, isEmpty);
      expect(
        seq.featureModelPath,
        equals('/tmp/delux_pos/lib/src/v1/note/models/note.dart'),
      );
      expect(
        seq.sharedModelPath,
        equals('/tmp/delux_pos/lib/src/shared/models/note.dart'),
      );
      expect(seq.reqModelPath, isNull);
    });

    test(''
        'Given a PUT sequence with model, reqModel, and multiple path parameters, '
        'When SequenceParamX getters are accessed, '
        'Then resolves isReturnParam, signatures, and extracted pathParams'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'update_note_item',
        action: HttpAction.put,
        routePath: '/notes/<note_id>/items/<id>',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_update_request',
      );

      expect(seq.isReturnParam, isTrue);
      expect(seq.returnType, equals('Future<Note>'));
      expect(seq.paramSignature, equals('NoteUpdateRequest noteUpdateRequest'));
      expect(seq.paramArg, equals('noteUpdateRequest'));
      expect(seq.pathParams, equals(['note_id', 'id']));
      expect(
        seq.reqModelPath,
        equals(
          '/tmp/delux_pos/lib/src/v1/note/models/note_update_request.dart',
        ),
      );
    });

    test(''
        'Given a DELETE sequence with neither model nor reqModel, '
        'When SequenceParamX getters are accessed, '
        'Then resolves isVoid and Future<void>'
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

      expect(seq.isVoid, isTrue);
      expect(seq.returnType, equals('Future<void>'));
    });
  });
}
