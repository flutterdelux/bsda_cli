import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:bsda_cli/infrastructure/visitors/feature_wiring_visitor.dart';
import 'package:test/test.dart';

void main() {
  group('FeatureWiringVisitor', () {
    test(''
        'Given DI registrations and router mounts for multiple features, '
        'When parsed with FeatureWiringVisitor, '
        'Then captures only statement ranges matching targetTypeNames'
        '', () {
      const code = '''
        void wire() {
          sl.registerLazySingleton<NoteRepository>(() => NoteRepository(sl()));
          sl.registerLazySingleton<UserRepository>(() => UserRepository(sl()));
          router.mount('/', sl<NoteHandler>().router.call);
          router.mount('/', sl<UserHandler>().router.call);
        }
      ''';

      final visitor = FeatureWiringVisitor(
        targetTypeNames: {'NoteRepository', 'NoteHandler'},
      );
      parseString(content: code).unit.accept(visitor);

      expect(visitor.statementRanges, hasLength(2));
      final firstMatched = code.substring(
        visitor.statementRanges[0].offset,
        visitor.statementRanges[0].end,
      );
      final secondMatched = code.substring(
        visitor.statementRanges[1].offset,
        visitor.statementRanges[1].end,
      );
      expect(firstMatched, contains('NoteRepository'));
      expect(secondMatched, contains('NoteHandler'));
    });
  });
}
