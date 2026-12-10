import 'dart:io';

import 'package:bsda_cli/domain/params/version_param.dart';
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
  group('VersionService', () {
    late Directory tempDir;
    late VersionService versionService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('version_service_test_');
      final dirService = DirectoryService();
      versionService = VersionService(
        directoryService: dirService,
        fileService: fileService,
        importService: ImportService(fileService: fileService),
        reportService: OperationReportService(directoryService: dirService),
        fixImportService: _NoopFixImportService(),
      );

      final serverPath = p.join(tempDir.path, 'bin', 'server.dart');
      await fileService.writeAsString(
        path: serverPath,
        content: '''
import 'package:shelf_router/shelf_router.dart';

Future<void> main() async {
  await setupGlobalDependencies(dbClient);

  final rootRouter = Router();
  rootRouter.get('/health', (_) => Response.ok('OK'));
}
''',
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a VersionParam for v1, '
        'When generate and remove are called, '
        'Then creates and wires v1 into bin/server.dart and cleanly removes them on remove'
        '', () async {
      final version = VersionParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        versionName: 'v1',
      );

      await versionService.generate(version: version, onProgress: (_) {});

      expect(
        await File(
          p.join(tempDir.path, 'lib', 'src', 'v1', 'v1.dart'),
        ).exists(),
        isTrue,
      );
      final wiredServer = await fileService.readAsString(
        p.join(tempDir.path, 'bin', 'server.dart'),
      );
      expect(
        wiredServer,
        contains("import 'package:delux_pos/src/v1/v1.dart';"),
      );
      expect(wiredServer, contains('registerV1Dependencies();'));
      expect(
        wiredServer,
        contains("rootRouter.mount('/api/v1', V1Router().router.call);"),
      );

      await versionService.remove(version: version, onProgress: (_) {});

      expect(
        await Directory(p.join(tempDir.path, 'lib', 'src', 'v1')).exists(),
        isFalse,
      );
      final cleanedServer = await fileService.readAsString(
        p.join(tempDir.path, 'bin', 'server.dart'),
      );
      expect(cleanedServer, isNot(contains('registerV1Dependencies();')));
      expect(cleanedServer, isNot(contains("'/api/v1'")));
    });
  });
}
