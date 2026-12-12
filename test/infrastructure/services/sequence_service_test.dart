import 'dart:io';

import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/model_param.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/infrastructure/services/feature_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/import_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/fix_import_service.dart';
import 'package:bsda_cli/infrastructure/services/model_service.dart';
import 'package:bsda_cli/infrastructure/services/sequence_service.dart';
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
  group('SequenceService', () {
    late Directory tempDir;
    late ModelService modelService;
    late SequenceService sequenceService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('sequence_service_test_');
      final dirService = DirectoryService();
      final importService = ImportService(fileService: fileService);
      final reportService = OperationReportService(
        directoryService: dirService,
      );
      final fixImport = _NoopFixImportService();

      modelService = ModelService(
        reportService: reportService,
        fileService: fileService,
      );
      sequenceService = SequenceService(
        fileService: fileService,
        importService: importService,
        modelService: modelService,
        reportService: reportService,
        fixImportService: fixImport,
      );

      final versionService = VersionService(
        directoryService: dirService,
        fileService: fileService,
        importService: importService,
        reportService: reportService,
        fixImportService: fixImport,
      );
      final featureService = FeatureService(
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
      await featureService.generate(
        feature: FeatureParam(
          backendName: 'delux_pos',
          backendPath: tempDir.path,
          versionName: 'v1',
          featureName: 'note',
        ),
        onProgress: (_) {},
      );

      await modelService.generate(
        model: ModelParam(
          backendName: 'delux_pos',
          backendPath: tempDir.path,
          versionName: 'v1',
          featureName: 'note',
          modelName: 'note',
          tableName: 'notes',
          props: const [
            PropModel(type: 'int', name: 'id', defaultValue: ''),
            PropModel(type: 'String', name: 'title', defaultValue: ''),
          ],
        ),
        onProgress: (_) {},
      );
      await modelService.generate(
        model: ModelParam(
          backendName: 'delux_pos',
          backendPath: tempDir.path,
          versionName: 'v1',
          featureName: 'note',
          modelName: 'note_create_request',
          props: const [
            PropModel(type: 'String', name: 'title', defaultValue: ''),
          ],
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
        'Given a POST sequence with withHurl true, '
        'When generate and remove are called, '
        'Then injects method/route across repo, service, handler, and note.hurl, and unjects cleanly on remove'
        '', () async {
      final seq = SequenceParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'create_note',
        action: HttpAction.post,
        routePath: '/notes',
        isList: false,
        modelName: 'note',
        reqModelName: 'note_create_request',
        withHurl: true,
      );

      await sequenceService.generate(sequence: seq, onProgress: (_) {});

      final repoContent = await fileService.readAsString(
        p.join(
          tempDir.path,
          'lib',
          'src',
          'v1',
          'note',
          'repositories',
          'note_repository.dart',
        ),
      );
      expect(repoContent, contains('Future<Note> createNote('));
      expect(repoContent, contains(r'INSERT INTO ${Note.tableName}'));

      final handlerContent = await fileService.readAsString(
        p.join(
          tempDir.path,
          'lib',
          'src',
          'v1',
          'note',
          'handlers',
          'note_handler.dart',
        ),
      );
      expect(handlerContent, contains("router.post('/notes', _createNote);"));
      expect(
        handlerContent,
        contains("ResponseHelper.methodNotAllowedExcept(['POST'])"),
      );

      final hurlContent = await fileService.readAsString(
        p.join(tempDir.path, 'test', 'hurl', 'v1', 'note.hurl'),
      );
      expect(hurlContent, contains('# @seq: create_note'));
      expect(hurlContent, contains('POST {{host}}/api/v1/notes'));

      await sequenceService.remove(sequence: seq, onProgress: (_) {});

      final cleanedHandler = await fileService.readAsString(
        p.join(
          tempDir.path,
          'lib',
          'src',
          'v1',
          'note',
          'handlers',
          'note_handler.dart',
        ),
      );
      expect(cleanedHandler, isNot(contains('_createNote')));
      expect(cleanedHandler, isNot(contains('methodNotAllowedExcept')));

      final cleanedHurl = await fileService.readAsString(
        p.join(tempDir.path, 'test', 'hurl', 'v1', 'note.hurl'),
      );
      expect(cleanedHurl.trim(), isEmpty);
    });

    test(''
        'Given the return model exists only in shared/models, '
        'When a sequence is generated, '
        'Then repository and service imports reference the shared model'
        '', () async {
      final featureModelPath = p.join(
        tempDir.path,
        'lib/src/v1/note/models/note.dart',
      );
      final sharedModelPath = p.join(
        tempDir.path,
        'lib/src/shared/models/note.dart',
      );
      final modelContent = await fileService.readAsString(featureModelPath);
      await fileService.delete(featureModelPath);
      await fileService.writeAsString(
        path: sharedModelPath,
        content: modelContent,
      );

      final sequence = SequenceParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        versionName: 'v1',
        featureName: 'note',
        sequenceName: 'get_note_list',
        action: HttpAction.get,
        routePath: '/notes',
        isList: true,
        modelName: 'note',
      );

      await sequenceService.generate(sequence: sequence, onProgress: (_) {});

      final repoPath = p.join(
        tempDir.path,
        'lib/src/v1/note/repositories/note_repository.dart',
      );
      final servicePath = p.join(
        tempDir.path,
        'lib/src/v1/note/services/note_service.dart',
      );
      final sharedImport = p.relative(
        sharedModelPath,
        from: p.dirname(repoPath),
      );

      expect(
        await fileService.readAsString(repoPath),
        contains("import '$sharedImport';"),
      );
      expect(
        await fileService.readAsString(servicePath),
        contains(
          "import '${p.relative(sharedModelPath, from: p.dirname(servicePath))}';",
        ),
      );
    });
  });
}
