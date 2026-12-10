import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/infrastructure/templates/handler/handler_helper.dart';
import 'package:test/test.dart';

void main() {
  group('HandlerHelper', () {
    group('buildRequestInput', () {
      test(''
          'Given a route with int and String path parameters and no body properties, '
          'When buildRequestInput is called, '
          'Then parses path params without RequestValidator body parsing'
          '', () {
        const seq = SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'get_note_detail',
          action: HttpAction.get,
          routePath: '/orgs/<org_slug>/notes/<id>',
          isList: false,
          modelName: 'note',
          reqModelName: 'note_detail_request',
        );
        const reqProps = [
          PropModel(type: 'String', name: 'org_slug', defaultValue: ''),
          PropModel(type: 'int', name: 'id', defaultValue: ''),
        ];

        final result = HandlerHelper.buildRequestInput(seq, reqProps);

        expect(result, contains("final orgSlug = request.params['orgSlug'];"));
        expect(
          result,
          contains("final id = int.tryParse(request.params['id'] ?? '');"),
        );
        expect(result, isNot(contains('RequestValidator.parseBody')));
        expect(
          result,
          contains('final noteDetailRequest = NoteDetailRequest.fromJson({'),
        );
        expect(result, contains("'org_slug': orgSlug,"));
        expect(result, contains("'id': id,"));
      });

      test(''
          'Given a PATCH sequence with path <id> and body fields, '
          'When buildRequestInput is called, '
          'Then marks body ValidationRules as optional (isRequired: false) and merges path id'
          '', () {
        const seq = SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'patch_note',
          action: HttpAction.patch,
          routePath: '/notes/<id>',
          isList: false,
          modelName: 'note',
          reqModelName: 'note_patch_request',
        );
        const reqProps = [
          PropModel(type: 'int', name: 'id', defaultValue: ''),
          PropModel(type: 'String', name: 'title', defaultValue: ''),
        ];

        final result = HandlerHelper.buildRequestInput(seq, reqProps);

        expect(result, contains('RequestValidator.parseBody'));
        expect(result, contains("allowedKeys: const {'title'}"));
        expect(
          result,
          contains(
            "ValidationRule(field: 'title', type: String, isRequired: false, isNullable: false),",
          ),
        );
        expect(result, contains('...payload,\n      \'id\': id,'));
      });
    });

    group('buildModelResponse', () {
      test(''
          'Given a list sequence, '
          'When buildModelResponse is called, '
          'Then returns ResponseHelper.fetched with mapped list'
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

        final result = HandlerHelper.buildModelResponse(seq);

        expect(result, contains('ResponseHelper.fetched('));
        expect(result, contains("resource: 'Note',"));
        expect(
          result,
          contains('data: result.map((e) => e.toJson()).toList(),'),
        );
      });

      test(''
          'Given single POST, PUT, and GET sequences, '
          'When buildModelResponse is called, '
          'Then returns created, updated, and found responses respectively'
          '', () {
        SequenceParam makeSeq(HttpAction action) => SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'note_op',
          action: action,
          routePath: '/notes',
          isList: false,
          modelName: 'note',
        );

        expect(
          HandlerHelper.buildModelResponse(makeSeq(HttpAction.post)),
          contains('ResponseHelper.created('),
        );
        expect(
          HandlerHelper.buildModelResponse(makeSeq(HttpAction.put)),
          contains('ResponseHelper.updated('),
        );
        expect(
          HandlerHelper.buildModelResponse(makeSeq(HttpAction.get)),
          contains('ResponseHelper.found('),
        );
      });
    });

    group('buildVoidResponse', () {
      test(''
          'Given POST, PUT, DELETE, and GET actions without return model, '
          'When buildVoidResponse is called, '
          'Then maps each action to its matching ResponseHelper method'
          '', () {
        SequenceParam makeVoidSeq(HttpAction action) => SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'note_op',
          action: action,
          routePath: '/notes',
          isList: false,
        );

        expect(
          HandlerHelper.buildVoidResponse(makeVoidSeq(HttpAction.post)),
          equals("return ResponseHelper.created(resource: 'Note');"),
        );
        expect(
          HandlerHelper.buildVoidResponse(makeVoidSeq(HttpAction.put)),
          equals("return ResponseHelper.updated(resource: 'Note');"),
        );
        expect(
          HandlerHelper.buildVoidResponse(makeVoidSeq(HttpAction.delete)),
          equals("return ResponseHelper.deleted(resource: 'Note');"),
        );
        expect(
          HandlerHelper.buildVoidResponse(makeVoidSeq(HttpAction.get)),
          equals("return ResponseHelper.fetched(resource: 'Note');"),
        );
      });
    });
  });
}
