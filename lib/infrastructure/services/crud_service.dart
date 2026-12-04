import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:dart_style/dart_style.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/cli_info.dart';
import '../../core/extensions/backend_param_x.dart';
import '../../core/extensions/crud_param_x.dart';
import '../../core/extensions/feature_param_x.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/crud_param.dart';
import '../templates/handler_method_template.dart';
import '../templates/prop_helper_template.dart';
import '../templates/repo_method_template.dart';
import '../templates/service_method_template.dart';
import '../visitors/feature_class_visitor.dart';
import 'helpers/file_service.dart';
import 'helpers/import_service.dart';
import 'helpers/operation_report_service.dart';
import 'model_service.dart';

class CrudService {
  final FileService _fileService;
  final ImportService _importService;
  final ModelService _modelService;
  final OperationReportService _reportService;

  const CrudService({
    required FileService fileService,
    required ImportService importService,
    required ModelService modelService,
    required OperationReportService reportService,
  }) : _fileService = fileService,
       _importService = importService,
       _modelService = modelService,
       _reportService = reportService;

  Future<void> generate({
    required CrudParam crud,
    required Function(String) onProgress,
  }) async {
    onProgress('Reading properties from model "${crud.modelName}.dart"...');
    final props = await _modelService.getPropsFromModelFile(crud.modelPath);
    if (props.isEmpty) {
      throw FormatException('No properties found in "${crud.modelPath}". ');
    }

    onProgress('Injecting CRUD methods into ${crud.repositoryClass}...');
    await _injectIntoRepository(crud, props);

    onProgress('Injecting CRUD methods into ${crud.serviceClass}...');
    await _injectIntoService(crud, props);

    onProgress(
      'Injecting CRUD routes & endpoints into ${crud.handlerClass}...',
    );
    await _injectIntoHandler(crud, props);
  }

  // ==================== Injection Helpers ====================

  Future<void> _injectIntoRepository(
    CrudParam crud,
    List<PropModel> props,
  ) async {
    final repoPath = crud.repositoryPath;
    if (!await _fileService.exists(repoPath)) {
      _reportService.addSkipped(repoPath);
      return;
    }

    final initialContent = await _fileService.readAsString(repoPath);
    if (initialContent.contains('find${crud.modelPascal}List')) {
      _reportService.addSkipped(repoPath);
      return;
    }

    await _importService.injectImport(
      path: repoPath,
      imports: {
        "import '${p.relative(crud.modelPath, from: p.dirname(repoPath))}';",
      },
    );

    String content = await _fileService.readAsString(repoPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = FeatureClassVisitor(targetClassName: crud.repositoryClass);
    unit.accept(visitor);

    if (visitor.classCloseBracketOffset == null) {
      _reportService.addSkipped(repoPath);
      return;
    }

    content = content.replaceRange(
      visitor.classCloseBracketOffset!,
      visitor.classCloseBracketOffset!,
      RepoMethodTemplate.build(crud, props),
    );

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: repoPath, content: formatted);
    _reportService.addInjected(repoPath);
  }

  Future<void> _injectIntoService(CrudParam crud, List<PropModel> props) async {
    final servicePath = crud.servicePath;
    if (!await _fileService.exists(servicePath)) {
      _reportService.addSkipped(servicePath);
      return;
    }

    final initialContent = await _fileService.readAsString(servicePath);
    if (initialContent.contains('get${crud.modelPascal}List')) {
      _reportService.addSkipped(servicePath);
      return;
    }

    final needsUuid = PropHelperTemplate.isUuidIdentifier(props.first);

    await _importService.injectImport(
      path: servicePath,
      imports: {
        if (needsUuid) "import 'package:uuid/uuid.dart';",
        "import '${p.relative(crud.modelPath, from: p.dirname(servicePath))}';",
      },
    );

    String content = await _fileService.readAsString(servicePath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = FeatureClassVisitor(targetClassName: crud.serviceClass);
    unit.accept(visitor);

    if (visitor.classCloseBracketOffset == null) {
      _reportService.addSkipped(servicePath);
      return;
    }

    content = content.replaceRange(
      visitor.classCloseBracketOffset!,
      visitor.classCloseBracketOffset!,
      ServiceMethodTemplate.build(crud, props),
    );

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: servicePath, content: formatted);
    _reportService.addInjected(servicePath);
  }

  Future<void> _injectIntoHandler(CrudParam crud, List<PropModel> props) async {
    final handlerPath = crud.handlerPath;
    if (!await _fileService.exists(handlerPath)) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    final initialContent = await _fileService.readAsString(handlerPath);
    if (initialContent.contains('_get${crud.modelPascal}List')) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    final handlerDir = p.dirname(handlerPath);
    await _importService.injectImport(
      path: handlerPath,
      imports:
          {
            crud.modelPath,
            crud.responseHelperPath,
            crud.requestValidatorPath,
            crud.fieldValidatorPath,
            crud.validationRulePath,
          }.map((e) {
            return "import '${p.relative(e, from: handlerDir)}';";
          }).toSet(),
    );

    String content = await _fileService.readAsString(handlerPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = FeatureClassVisitor(targetClassName: crud.handlerClass);
    unit.accept(visitor);

    if (visitor.classCloseBracketOffset == null ||
        visitor.returnRouterOffset == null) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    // Sisipkan dari offset terbesar (akhir class) ke terkecil (sebelum return router;)
    content = content.replaceRange(
      visitor.classCloseBracketOffset!,
      visitor.classCloseBracketOffset!,
      HandlerMethodTemplate.buildMethods(crud, props),
    );
    content = content.replaceRange(
      visitor.returnRouterOffset!,
      visitor.returnRouterOffset!,
      HandlerMethodTemplate.buildRoutes(crud, props),
    );

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: handlerPath, content: formatted);
    _reportService.addInjected(handlerPath);
  }
}
