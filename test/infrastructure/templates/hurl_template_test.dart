import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/hurl_template.dart';
import 'package:test/test.dart';

void main() {
  group('HurlTemplate', () {
    test(''
        'Given a POST sequence with return model and body properties, '
        'When buildBlock is called, '
        'Then generates POST request with JSON sample body, HTTP 201, and [Captures] id'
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
        PropModel(type: 'int', name: 'priority', defaultValue: ''),
        PropModel(type: 'double', name: 'rating', defaultValue: ''),
        PropModel(type: 'bool', name: 'is_pinned', defaultValue: ''),
        PropModel(type: 'DateTime', name: 'due_date', defaultValue: ''),
      ];

      final result = HurlTemplate.buildBlock(seq, reqProps: reqProps);

      expect(result, contains('# @seq: create_note'));
      expect(result, contains('POST {{host}}/api/v1/notes'));
      expect(result, contains('Content-Type: application/json'));
      expect(result, contains('"title": "sample_title"'));
      expect(result, contains('"priority": 1'));
      expect(result, contains('"rating": 10.0'));
      expect(result, contains('"is_pinned": true'));
      expect(result, contains('"due_date": "2026-01-01T00:00:00Z"'));
      expect(result, contains('HTTP 201'));
      expect(result, contains('[Captures]\nnote_id: jsonpath "\$.data.id"'));
    });

    test(''
        'Given a GET detail sequence with <id> and custom <org_id> path parameters, '
        'When buildBlock is called, '
        'Then replaces <id> with {{feature_id}}, other params with 1, and omits JSON body'
        '', () {
      const seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'get_note_detail',
        action: HttpAction.get,
        routePath: '/orgs/<org_id>/notes/<id>',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_detail_request',
      );
      const reqProps = [
        PropModel(type: 'int', name: 'org_id', defaultValue: ''),
        PropModel(type: 'int', name: 'id', defaultValue: ''),
      ];

      final result = HurlTemplate.buildBlock(seq, reqProps: reqProps);

      expect(result, contains('GET {{host}}/api/v1/orgs/1/notes/{{note_id}}'));
      expect(result, isNot(contains('Content-Type: application/json')));
      expect(result, contains('HTTP 200'));
      expect(result, isNot(contains('[Captures]')));
    });

    test(''
        'Given a DELETE sequence without return model, '
        'When buildBlock is called, '
        'Then expects HTTP 204 status code'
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

      final result = HurlTemplate.buildBlock(seq);

      expect(result, contains('DELETE {{host}}/api/v1/notes/{{note_id}}'));
      expect(result, contains('HTTP 204'));
    });
  });
}
