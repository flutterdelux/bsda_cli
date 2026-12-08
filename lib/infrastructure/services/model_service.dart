import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;

import '../../core/extensions/feature_param_x.dart';
import '../../core/extensions/model_param_x.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/model_param.dart';
import '../templates/model_template.dart';

import '../visitors/model_visitor.dart';
import 'helpers/file_service.dart';
import 'helpers/operation_report_service.dart';

class ModelService {
  final OperationReportService _reportService;
  final FileService _fileService;

  const ModelService({
    required OperationReportService reportService,
    required FileService fileService,
  }) : _reportService = reportService,
       _fileService = fileService;

  Future<void> generate({
    required ModelParam model,
    required Function(String) onProgress,
  }) async {
    onProgress('Creating model file "${model.modelName}.dart"...');
    await _createModel(model);
  }

  Future<void> remove({
    required ModelParam model,
    required Function(String) onProgress,
  }) async {
    onProgress('Checking model references...');
    await _ensureNoLayerReferences(model);

    onProgress('Removing model file "${model.modelName}.dart"...');
    await _removeModel(model);
  }

  Future<List<PropModel>> getPropsFromModelFile(String modelPath) async {
    if (!await _fileService.exists(modelPath)) return [];

    try {
      final content = await _fileService.readAsString(modelPath);
      final result = parseString(content: content);

      final visitor = ModelVisitor();
      result.unit.accept(visitor);

      return visitor.props;
    } catch (_) {
      return [];
    }
  }

  Future<bool> hasTableNameInModelFile(String modelPath) async {
    if (!await _fileService.exists(modelPath)) return false;

    try {
      final content = await _fileService.readAsString(modelPath);
      final result = parseString(content: content);
      final visitor = ModelVisitor();
      result.unit.accept(visitor);
      return visitor.hasTableName;
    } catch (_) {
      return false;
    }
  }

  // ==================== Generation Helper ====================

  Future<void> _createModel(ModelParam model) async {
    final content = ModelTemplate.build(model);
    final path = model.modelPath;

    await _fileService.writeAsString(path: path, content: content);
    _reportService.addCreated(path);
  }

  // ===================== Remove Helper =========================

  Future<void> _ensureNoLayerReferences(ModelParam model) async {
    final layerFiles = [
      model.handlerPath,
      model.servicePath,
      model.repositoryPath,
    ];

    for (final layerPath in layerFiles) {
      if (!await _fileService.exists(layerPath)) continue;

      final relativeImport = p.relative(
        model.modelPath,
        from: p.dirname(layerPath),
      );
      final importDirective = "import '$relativeImport';";
      final content = await _fileService.readAsString(layerPath);

      if (content.contains(importDirective)) {
        throw StateError(
          'Model "${model.modelName}" is still imported in ${p.basename(layerPath)}. '
          'Remove the dependent sequence(s) first using "bsda rm --seq".',
        );
      }
    }
  }

  Future<void> _removeModel(ModelParam model) async {
    final basePath = model.modelPath;
    if (!await _fileService.exists(basePath)) {
      _reportService.addSkipped(basePath);
      return;
    }

    await _fileService.delete(basePath);
    _reportService.addRemoved(basePath);

    const generatedSuffixes = ['.freezed.dart', '.g.dart'];
    for (final suffix in generatedSuffixes) {
      final path = basePath.replaceAll('.dart', suffix);
      if (await _fileService.exists(path)) {
        await _fileService.delete(path);
        _reportService.addRemoved(path);
      }
    }
  }
}
