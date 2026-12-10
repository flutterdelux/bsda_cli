import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/presentation/resolvers/sequence_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('SequenceResolver', () {
    const feature = FeatureParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
      versionName: 'v1',
      featureName: 'note',
    );

    test(''
        'Given valid POST sequence parameters with relative path without leading slash, '
        'When resolve is called, '
        'Then normalizes routePath with leading slash and returns SequenceParam'
        '', () {
      final result = SequenceResolver.resolve(
        data: {
          SequenceResolverKeys.seq: 'create_note',
          SequenceResolverKeys.action: 'post',
          SequenceResolverKeys.path: 'notes',
          SequenceResolverKeys.model: 'note',
          SequenceResolverKeys.req: 'note_create_request',
          SequenceResolverKeys.withHurl: true,
        },
        feature: feature,
      );

      expect(result.sequenceName, equals('create_note'));
      expect(result.action, equals(HttpAction.post));
      expect(result.routePath, equals('/notes'));
      expect(result.modelName, equals('note'));
      expect(result.reqModelName, equals('note_create_request'));
      expect(result.withHurl, isTrue);
    });

    test(''
        'Given invalid action/model/req combinations, '
        'When resolve is called, '
        'Then throws FormatException enforcing combination rules'
        '', () {
      // GET tanpa model
      expect(
        () => SequenceResolver.resolve(
          data: {
            SequenceResolverKeys.seq: 'get_note',
            SequenceResolverKeys.action: 'get',
            SequenceResolverKeys.path: '/notes',
          },
          feature: feature,
        ),
        throwsFormatException,
      );

      // POST tanpa req
      expect(
        () => SequenceResolver.resolve(
          data: {
            SequenceResolverKeys.seq: 'create_note',
            SequenceResolverKeys.action: 'post',
            SequenceResolverKeys.path: '/notes',
            SequenceResolverKeys.model: 'note',
          },
          feature: feature,
        ),
        throwsFormatException,
      );

      // DELETE dengan model tapi tanpa req
      expect(
        () => SequenceResolver.resolve(
          data: {
            SequenceResolverKeys.seq: 'delete_note',
            SequenceResolverKeys.action: 'delete',
            SequenceResolverKeys.path: '/notes',
            SequenceResolverKeys.model: 'note',
          },
          feature: feature,
        ),
        throwsFormatException,
      );

      // --list tanpa model
      expect(
        () => SequenceResolver.resolve(
          data: {
            SequenceResolverKeys.seq: 'delete_list',
            SequenceResolverKeys.action: 'delete',
            SequenceResolverKeys.path: '/notes',
            SequenceResolverKeys.isList: true,
          },
          feature: feature,
        ),
        throwsFormatException,
      );
    });

    test(''
        'Given only sequence name when isRemoval is true, '
        'When resolve is called, '
        'Then skips combination rules and returns SequenceParam'
        '', () {
      final result = SequenceResolver.resolve(
        data: {SequenceResolverKeys.seq: 'get_note_detail'},
        feature: feature,
        isRemoval: true,
      );

      expect(result.sequenceName, equals('get_note_detail'));
    });
  });
}
