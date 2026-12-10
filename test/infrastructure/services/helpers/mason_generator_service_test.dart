import 'dart:convert';
import 'dart:io';

import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/mason_generator_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:mason/mason.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('MasonGeneratorService', () {
    late Directory tempDir;
    late OperationReportService reportService;
    late MasonGeneratorService generatorService;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('mason_gen_test_');
      final dirService = DirectoryService();
      reportService = OperationReportService(directoryService: dirService);
      generatorService = MasonGeneratorService(
        directoryService: dirService,
        reportService: reportService,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given an in-memory MasonBundle with normal, .gitkeep, and .g.dart files, '
        'When generate is called, '
        'Then renders files to disk and records created paths excluding .g.dart'
        '', () async {
      final bundle = MasonBundle(
        name: 'sample_brick',
        description: 'Sample bundle',
        version: '0.1.0',
        files: [
          MasonBundledFile(
            'lib/{{name}}.dart',
            base64Encode(utf8.encode('class {{name}} {}')),
            'text',
          ),
          MasonBundledFile(
            'models/.gitkeep',
            base64Encode(utf8.encode('')),
            'text',
          ),
          MasonBundledFile(
            'lib/{{name}}.g.dart',
            base64Encode(utf8.encode('// generated')),
            'text',
          ),
        ],
      );

      await generatorService.generate(
        bundle: bundle,
        targetPath: tempDir.path,
        vars: {'name': 'Note'},
      );

      final generatedDart = File(p.join(tempDir.path, 'lib', 'Note.dart'));
      expect(await generatedDart.exists(), isTrue);
      expect(await generatedDart.readAsString(), equals('class Note {}'));

      final report = reportService
          .generateReport(operationLabel: 'Mason Summary')
          .toString();
      expect(report, contains('Note.dart'));
      expect(report, contains('models'));
      expect(report, isNot(contains('Note.g.dart')));
    });
  });
}
