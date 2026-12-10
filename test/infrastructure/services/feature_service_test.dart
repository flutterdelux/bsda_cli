import 'dart:io';

import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/infrastructure/services/feature_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/import_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/fix_import_service.dart';
import 'package:bsda_cli/infrastructure/services/version_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _NoopFixImportService extends FixImportService {
  _NoopFixImportService() : super(processService: ProcessService());

  @override
  Future<void> fixImport(
    String path, {
    required Function(String) onProgress,
  }) async {}
}

void main() {
  group('FeatureService', () {
    late Directory tempDir;
    late FeatureService featureService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('feature_service_test_');
      final dirService = DirectoryService();
      final importService = ImportService(fileService: fileService);
      final reportService = OperationReportService(
        directoryService: dirService,
      );
      final fixImport = _NoopFixImportService();

      final versionService = VersionService(
        directoryService: dirService,
        fileService: fileService,
        importService: importService,
        reportService: reportService,
        fixImportService: fixImport,
      );
      featureService = FeatureService(
        fileService: fileService,
        importService: importService,
        reportService: reportService,
        fixImportService: fixImport,
        directoryService: dirService,
      );

      await versionService.generate(
        version: VersionParam(
          backendName: 'delux_pos',
          backendPath: tempDir.path,
          versionName: 'v1',
        ),
        onProgress: (_) {},
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a FeatureParam for note under v1, '
        'When generate and remove are called, '
        'Then scaffolds feature files, wires DI/router/hurl, and cleans everything on remove'
        '', () async {
      final feature = FeatureParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        versionName: 'v1',
        featureName: 'note',
      );

      await featureService.generate(feature: feature, onProgress: (_) {});

      final hurlFile = File(
        p.join(tempDir.path, 'test', 'hurl', 'v1', 'note.hurl'),
      );
      expect(await hurlFile.exists(), isTrue);

      final v1Injection = await fileService.readAsString(
        p.join(tempDir.path, 'lib', 'src', 'v1', 'v1_injection.dart'),
      );
      expect(v1Injection, contains('registerLazySingleton<NoteRepository>'));
      expect(v1Injection, contains('registerLazySingleton<NoteService>'));
      expect(v1Injection, contains('registerLazySingleton<NoteHandler>'));

      final v1Router = await fileService.readAsString(
        p.join(tempDir.path, 'lib', 'src', 'v1', 'v1_router.dart'),
      );
      expect(
        v1Router,
        contains(
          "router.mount('/', sl<NoteHandler>(instanceName: 'v1').router.call);",
        ),
      );

      await featureService.remove(feature: feature, onProgress: (_) {});

      expect(
        await Directory(
          p.join(tempDir.path, 'lib', 'src', 'v1', 'note'),
        ).exists(),
        isFalse,
      );
      expect(await hurlFile.exists(), isFalse);
      final cleanedRouter = await fileService.readAsString(
        p.join(tempDir.path, 'lib', 'src', 'v1', 'v1_router.dart'),
      );
      expect(cleanedRouter, isNot(contains('NoteHandler')));
    });
  });
}
