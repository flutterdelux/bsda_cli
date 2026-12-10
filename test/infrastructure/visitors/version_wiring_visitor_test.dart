import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/version_wiring_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('VersionWiringVisitor', () {
    test(''
        'Given server main wiring v1 and v2 dependencies and router mounts, '
        'When parsed with VersionWiringVisitor for v1, '
        'Then captures only v1 DI call and v1 mount statement ranges'
        '', () {
      const code = '''
        void main() {
          registerV1Dependencies();
          registerV2Dependencies();

          rootRouter.mount('/api/v1', V1Router().router.call);
          rootRouter.mount('/api/v2', V2Router().router.call);
        }
      ''';

      final visitor = VersionWiringVisitor(
        versionUpper: 'V1',
        versionLower: 'v1',
      );
      parseString(content: code).unit.accept(visitor);

      expect(visitor.statementRanges, hasLength(2));
      expect(
        code.substring(
          visitor.statementRanges[0].offset,
          visitor.statementRanges[0].end,
        ),
        equals('registerV1Dependencies();'),
      );
      expect(
        code.substring(
          visitor.statementRanges[1].offset,
          visitor.statementRanges[1].end,
        ),
        equals("rootRouter.mount('/api/v1', V1Router().router.call);"),
      );
    });
  });
}
