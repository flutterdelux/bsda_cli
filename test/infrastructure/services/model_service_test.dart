import 'dart:io';

import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/model_param.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/model_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('ModelService', () {
    late Directory tempDir;
    late ModelService modelService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('model_service_test_');
      modelService = ModelService(
        reportService: OperationReportService(
          directoryService: DirectoryService(),
        ),
        fileService: fileService,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a ModelParam with tableName and properties, '
        'When generate, getPropsFromModelFile, hasTableNameInModelFile, and remove are called, '
        'Then creates model, reads AST metadata accurately, and removes generated files'
        '', () async {
      final model = ModelParam(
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
      );

      await modelService.generate(model: model, onProgress: (_) {});

      final modelPath = p.join(
        tempDir.path,
        'lib',
        'src',
        'v1',
        'note',
        'models',
        'note.dart',
      );
      expect(await modelService.hasTableNameInModelFile(modelPath), isTrue);
      final props = await modelService.getPropsFromModelFile(modelPath);
      expect(props.map((e) => e.name).toList(), equals(['id', 'title']));

      // Simulasikan file .freezed.dart dan .g.dart ikut ada
      final freezedPath = modelPath.replaceAll('.dart', '.freezed.dart');
      final gPath = modelPath.replaceAll('.dart', '.g.dart');
      await fileService.writeAsString(path: freezedPath, content: '// freezed');
      await fileService.writeAsString(path: gPath, content: '// g');

      await modelService.remove(model: model, onProgress: (_) {});

      expect(await File(modelPath).exists(), isFalse);
      expect(await File(freezedPath).exists(), isFalse);
      expect(await File(gPath).exists(), isFalse);
    });

    test(''
        'Given a model still imported by NoteHandler, '
        'When remove is called, '
        'Then throws StateError preventing broken imports'
        '', () async {
      final model = ModelParam(
        backendName: 'delux_pos',
        backendPath: tempDir.path,
        versionName: 'v1',
        featureName: 'note',
        modelName: 'note_create_request',
        props: const [
          PropModel(type: 'String', name: 'title', defaultValue: ''),
        ],
      );

      await modelService.generate(model: model, onProgress: (_) {});

      final handlerPath = p.join(
        tempDir.path,
        'lib',
        'src',
        'v1',
        'note',
        'handlers',
        'note_handler.dart',
      );
      await fileService.writeAsString(
        path: handlerPath,
        content:
            "import '../models/note_create_request.dart';\nclass NoteHandler {}",
      );

      expect(
        () => modelService.remove(model: model, onProgress: (_) {}),
        throwsStateError,
      );
    });
  });
}
