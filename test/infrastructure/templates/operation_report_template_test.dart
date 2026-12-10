import 'dart:collection';

import 'package:bsda_cli/infrastructure/templates/operation_report_template.dart';
import 'package:test/test.dart';

void main() {
  group('OperationReportTemplate', () {
    test(''
        'Given empty path sets across all categories, '
        'When build is called, '
        'Then outputs no file change detected message'
        '', () {
      final result = OperationReportTemplate.build(
        operationLabel: 'Test Summary',
        createdPaths: SplayTreeSet(),
        injectedPaths: SplayTreeSet(),
        unjectedPaths: SplayTreeSet(),
        removedPaths: SplayTreeSet(),
        skippedPaths: SplayTreeSet(),
      ).toString();

      expect(result, contains('Test Summary:'));
      expect(result, contains('- no file change detected'));
    });

    test(''
        'Given populated created, injected, and removed path sets, '
        'When build is called, '
        'Then renders only non-empty sections with item counts'
        '', () {
      final result = OperationReportTemplate.build(
        operationLabel: 'Feature Generation Summary',
        createdPaths: SplayTreeSet.from(['lib/src/v1/note/note_handler.dart']),
        injectedPaths: SplayTreeSet.from(['lib/src/v1/v1_router.dart']),
        unjectedPaths: SplayTreeSet(),
        removedPaths: SplayTreeSet.from(['lib/src/v1/old/old.dart']),
        skippedPaths: SplayTreeSet(),
      ).toString();

      expect(result, contains('✨ Created (1)'));
      expect(result, contains('💉 Injected (1)'));
      expect(result, contains('🗑️ Removed (1)'));
      expect(result, isNot(contains('🧪 Unjected')));
      expect(result, isNot(contains('⏭️ Skipped')));
    });

    test(''
        'Given package sets for configure report, '
        'When buildConfigure is called, '
        'Then renders added, removed, and retained sections accurately'
        '', () {
      final result = OperationReportTemplate.buildConfigure(
        operationLabel: 'Configure Summary',
        addedPackages: SplayTreeSet.from(['shelf']),
        removedPackages: SplayTreeSet(),
        retainedPackages: SplayTreeSet.from(['args']),
      ).toString();

      expect(result, contains('✨ Added (1)'));
      expect(result, contains('🛡️ Retained (1)'));
      expect(result, isNot(contains('🗑️ Removed')));
    });
  });
}
