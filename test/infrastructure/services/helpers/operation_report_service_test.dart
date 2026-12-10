import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('OperationReportService', () {
    late OperationReportService reportService;
    final rootPath = Directory.current.path;

    setUp(() {
      reportService = OperationReportService(
        directoryService: DirectoryService(),
      );
    });

    test(''
        'Given absolute and .gitkeep paths recorded across categories, '
        'When generateReport is called, '
        'Then normalizes paths relative to workspace root and resets state'
        '', () {
      reportService.addCreated(
        p.join(rootPath, 'lib', 'src', 'v1', 'note', '.gitkeep'),
      );
      reportService.addInjected(
        p.join(rootPath, 'lib', 'src', 'v1', 'v1_router.dart'),
      );
      reportService.addUnjected(
        p.join(rootPath, 'test', 'hurl', 'v1', 'note.hurl'),
      );
      reportService.addRemoved(p.join(rootPath, 'migrations', '001_init.sql'));
      reportService.addSkipped(p.join(rootPath, 'migrations', '002_skip.sql'));

      final report = reportService
          .generateReport(operationLabel: 'Test Operation')
          .toString();

      expect(report, contains('lib/src/v1/note'));
      expect(report, isNot(contains('.gitkeep')));
      expect(report, contains('lib/src/v1/v1_router.dart'));
      expect(report, contains('test/hurl/v1/note.hurl'));
      expect(report, contains('migrations/001_init.sql'));
      expect(report, contains('migrations/002_skip.sql'));

      final secondReport = reportService
          .generateReport(operationLabel: 'Second Run')
          .toString();
      expect(secondReport, contains('- no file change detected'));
    });

    test(''
        'Given added, removed, and retained packages, '
        'When generatePackageReport is called, '
        'Then formats package sections and resets package state'
        '', () {
      reportService.addAddedPackages('shelf');
      reportService.addRemovedPackages('http');
      reportService.addRetainedPackages('args');

      final report = reportService
          .generatePackageReport(operationLabel: 'Package Summary')
          .toString();

      expect(report, contains('✨ Added (1)\n   shelf'));
      expect(report, contains('🗑️ Removed (1)\n   http'));
      expect(report, contains('🛡️ Retained (1)\n   args'));
    });
  });
}
