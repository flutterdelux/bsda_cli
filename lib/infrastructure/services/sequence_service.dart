import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:dart_style/dart_style.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/cli_info.dart';
import '../../core/extensions/backend_param_x.dart';
import '../../core/extensions/feature_param_x.dart';
import '../../core/extensions/sequence_param_x.dart';
import '../../domain/enums/http_action.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/sequence_param.dart';
import '../templates/handler/handler_template.dart';
import '../templates/hurl_template.dart';
import '../templates/prop_helper_template.dart';
import '../templates/repository/repo_template.dart';
import '../templates/service/service_template.dart';
import '../visitors/feature_class_visitor.dart';
import '../visitors/handler_router_visitor.dart';
import '../visitors/method_visitor.dart';
import 'helpers/file_service.dart';
import 'helpers/import_service.dart';
import 'helpers/operation_report_service.dart';
import 'maintenance/fix_import_service.dart';
import 'model_service.dart';

class SequenceService {
  final FileService _fileService;
  final ImportService _importService;
  final ModelService _modelService;
  final OperationReportService _reportService;
  final FixImportService _fixImportService;

  const SequenceService({
    required FileService fileService,
    required ImportService importService,
    required ModelService modelService,
    required OperationReportService reportService,
    required FixImportService fixImportService,
  }) : _fileService = fileService,
       _importService = importService,
       _modelService = modelService,
       _reportService = reportService,
       _fixImportService = fixImportService;

  Future<void> generate({
    required SequenceParam sequence,
    required Function(String) onProgress,
  }) async {
    String? modelPath;
    if (sequence.hasModel) {
      final featureModelPath = sequence.featureModelPath!;
      final sharedModelPath = sequence.sharedModelPath!;
      if (await _fileService.exists(featureModelPath)) {
        modelPath = featureModelPath;
      } else if (await _fileService.exists(sharedModelPath)) {
        modelPath = sharedModelPath;
      } else {
        throw StateError(
          'Model "${sequence.modelName}.dart" not found at '
          '$featureModelPath or $sharedModelPath.',
        );
      }
    }

    final reqModelPath = sequence.reqModelPath;
    if (reqModelPath != null && !await _fileService.exists(reqModelPath)) {
      throw StateError(
        'Request model "${sequence.reqModelName}.dart" not found at $reqModelPath.',
      );
    }

    final modelProps = modelPath != null
        ? await _modelService.getPropsFromModelFile(modelPath)
        : <PropModel>[];

    final reqProps = reqModelPath != null
        ? await _modelService.getPropsFromModelFile(reqModelPath)
        : <PropModel>[];

    final hasTableName =
        modelPath != null &&
        await _modelService.hasTableNameInModelFile(modelPath);

    onProgress('Injecting method into ${sequence.repositoryClass}...');
    await _injectMethodIntoRepository(
      sequence: sequence,
      modelPath: modelPath,
      reqModelPath: reqModelPath,
      modelProps: modelProps,
      reqProps: reqProps,
      hasTableName: hasTableName,
    );

    onProgress('Injecting method into ${sequence.serviceClass}...');
    await _injectMethodIntoService(
      sequence,
      modelPath: modelPath,
      reqModelPath: reqModelPath,
    );

    onProgress('Injecting method into ${sequence.handlerClass}...');
    await _injectMethodIntoHandler(
      sequence,
      reqProps,
      reqModelPath: reqModelPath,
    );

    onProgress('Injecting route into ${sequence.handlerClass}...');
    await _injectRouteIntoHandler(sequence);

    if (sequence.withHurl) {
      onProgress('Injecting Hurl request into feature hurl...');
      await _injectIntoFeatureHurl(sequence, reqProps);
    }
  }

  Future<void> remove({
    required SequenceParam sequence,
    required Function(String) onProgress,
  }) async {
    onProgress('Unjecting route from ${sequence.handlerClass}...');
    await _unjectRouteFromHandler(sequence);

    onProgress('Unjecting method from ${sequence.handlerClass}...');
    await _unjectMethodFromHandler(sequence);

    onProgress('Unjecting method from ${sequence.serviceClass}...');
    await _unjectMethodFromService(sequence);

    onProgress('Unjecting method from ${sequence.repositoryClass}...');
    await _unjectMethodFromRepository(sequence);

    onProgress('Unjecting Hurl request from feature hurl...');
    await _unjectFromFeatureHurl(sequence);

    await _fixImportService.fixImport(
      sequence.backendPath,
      onProgress: onProgress,
    );
  }

  // ==================== Injection Helpers ====================

  Future<void> _injectMethodIntoRepository({
    required SequenceParam sequence,
    required String? modelPath,
    required String? reqModelPath,
    required List<PropModel> modelProps,
    required List<PropModel> reqProps,
    required bool hasTableName,
  }) async {
    final repoPath = sequence.repositoryPath;
    if (!await _fileService.exists(repoPath)) {
      _reportService.addSkipped(repoPath);
      return;
    }

    final initialContent = await _fileService.readAsString(repoPath);
    if (initialContent.contains('${sequence.methodCamel}(')) {
      _reportService.addSkipped(repoPath);
      return;
    }

    final repoDir = p.dirname(repoPath);
    final needsUuid = modelProps.any(
      (prop) =>
          !reqProps.any((r) => r.name == prop.name) &&
          PropHelperTemplate.isUuidIdentifier(prop),
    );
    final modelPaths = <String>{?modelPath, ?reqModelPath};

    await _importService.injectImport(
      path: repoPath,
      imports: {
        "import 'package:postgres/postgres.dart';",
        if (needsUuid) "import 'package:uuid/uuid.dart';",
        ...modelPaths.map(
          (path) => "import '${p.relative(path, from: repoDir)}';",
        ),
      },
    );

    var content = await _fileService.readAsString(repoPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = FeatureClassVisitor(
      targetClassName: sequence.repositoryClass,
    );
    unit.accept(visitor);

    if (visitor.classCloseBracketOffset == null) {
      _reportService.addSkipped(repoPath);
      return;
    }

    content = content.replaceRange(
      visitor.classCloseBracketOffset!,
      visitor.classCloseBracketOffset!,
      RepoTemplate.buildMethod(
        seq: sequence,
        modelProps: modelProps,
        reqProps: reqProps,
        hasTableName: hasTableName,
      ),
    );

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: repoPath, content: formatted);
    _reportService.addInjected(repoPath);
  }

  Future<void> _injectMethodIntoService(
    SequenceParam seq, {
    required String? modelPath,
    required String? reqModelPath,
  }) async {
    final servicePath = seq.servicePath;
    if (!await _fileService.exists(servicePath)) {
      _reportService.addSkipped(servicePath);
      return;
    }

    final initialContent = await _fileService.readAsString(servicePath);
    if (initialContent.contains('${seq.methodCamel}(')) {
      _reportService.addSkipped(servicePath);
      return;
    }

    final needsAppException =
        (seq.isReturnParam && !seq.isList && seq.action != HttpAction.post) ||
        (seq.isReturn && !seq.isList) ||
        (seq.isParam && seq.action == HttpAction.delete);

    final filePaths = <String>{
      if (needsAppException) seq.appExceptionPath,
      ?modelPath,
      ?reqModelPath,
    };

    await _importService.injectImport(
      path: servicePath,
      imports: filePaths
          .map(
            (path) =>
                "import '${p.relative(path, from: p.dirname(servicePath))}';",
          )
          .toSet(),
    );

    var content = await _fileService.readAsString(servicePath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = FeatureClassVisitor(targetClassName: seq.serviceClass);
    unit.accept(visitor);

    if (visitor.classCloseBracketOffset == null) {
      _reportService.addSkipped(servicePath);
      return;
    }

    content = content.replaceRange(
      visitor.classCloseBracketOffset!,
      visitor.classCloseBracketOffset!,
      ServiceTemplate.buildMethod(seq),
    );

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: servicePath, content: formatted);
    _reportService.addInjected(servicePath);
  }

  Future<void> _injectMethodIntoHandler(
    SequenceParam seq,
    List<PropModel> reqProps, {
    required String? reqModelPath,
  }) async {
    final handlerPath = seq.handlerPath;
    if (!await _fileService.exists(handlerPath)) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    final initialContent = await _fileService.readAsString(handlerPath);
    if (initialContent.contains('${seq.handlerMethodName}(')) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    final handlerDir = p.dirname(handlerPath);
    final pathKeys = seq.pathParams;
    final bodyProps = reqProps
        .where((p) => !pathKeys.contains(p.name))
        .toList();
    final needsValidators = seq.hasReq && bodyProps.isNotEmpty;

    final filePaths = <String>{
      seq.responseHelperPath,
      if (needsValidators) ...{
        seq.requestValidatorPath,
        seq.fieldValidatorPath,
        seq.validationRulePath,
      },
      ?reqModelPath,
    };

    await _importService.injectImport(
      path: handlerPath,
      imports: {
        "import 'package:shelf/shelf.dart';",
        ...filePaths
            .map((path) => "import '${p.relative(path, from: handlerDir)}';")
            .toSet(),
      },
    );

    var content = await _fileService.readAsString(handlerPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = HandlerRouterVisitor(
      targetClassName: seq.handlerClass,
      targetRoutePath: seq.routePath,
    );
    unit.accept(visitor);

    if (visitor.classCloseBracketOffset == null) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    content = content.replaceRange(
      visitor.classCloseBracketOffset!,
      visitor.classCloseBracketOffset!,
      HandlerTemplate.buildMethod(seq, reqProps: reqProps),
    );

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: handlerPath, content: formatted);
    _reportService.addInjected(handlerPath);
  }

  Future<void> _injectRouteIntoHandler(SequenceParam seq) async {
    final handlerPath = seq.handlerPath;
    if (!await _fileService.exists(handlerPath)) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    var content = await _fileService.readAsString(handlerPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = HandlerRouterVisitor(
      targetClassName: seq.handlerClass,
      targetRoutePath: seq.routePath,
    );
    unit.accept(visitor);

    if (visitor.returnRouterOffset == null) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    final actionUpper = seq.action.value.toUpperCase();
    if (visitor.activeMethodsForPath.contains(actionUpper)) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    await _importService.injectImport(
      path: handlerPath,
      imports: {
        "import '${p.relative(seq.responseHelperPath, from: p.dirname(handlerPath))}';",
      },
    );

    // Baca ulang setelah ImportService memperbarui file agar offset akurat
    content = await _fileService.readAsString(handlerPath);
    final freshUnit = parseString(
      content: content,
      throwIfDiagnostics: false,
    ).unit;
    final freshVisitor = HandlerRouterVisitor(
      targetClassName: seq.handlerClass,
      targetRoutePath: seq.routePath,
    );
    freshUnit.accept(freshVisitor);

    if (freshVisitor.returnRouterOffset == null) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    final updatedMethods = [...freshVisitor.activeMethodsForPath, actionUpper];
    final newAllStatement = HandlerTemplate.buildMethodNotAllowedRoute(
      seq.routePath,
      updatedMethods,
    );
    final newRouteLine = HandlerTemplate.buildRoute(seq);

    final allRange = freshVisitor.existingAllRouteRange;
    if (allRange != null) {
      // Overwrite router.all lama (offset lebih besar) lalu sisipkan route baru di atasnya
      content = content.replaceRange(
        allRange.offset,
        allRange.end,
        newAllStatement.trimLeft(),
      );
      content = content.replaceRange(
        allRange.offset,
        allRange.offset,
        newRouteLine,
      );
    } else {
      // Belum ada router.all untuk path ini -> sisipkan route + router.all sebelum return router;
      content = content.replaceRange(
        freshVisitor.returnRouterOffset!,
        freshVisitor.returnRouterOffset!,
        '$newRouteLine$newAllStatement\n\n',
      );
    }

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: handlerPath, content: formatted);
    _reportService.addInjected(handlerPath);
  }

  Future<void> _injectIntoFeatureHurl(
    SequenceParam seq,
    List<PropModel> reqProps,
  ) async {
    final hurlPath = seq.featureHurlPath;
    final existed = await _fileService.exists(hurlPath);
    if (!existed) {
      await _fileService.create(hurlPath);
    }

    final current = (await _fileService.readAsString(hurlPath)).trim();
    final newBlock = HurlTemplate.buildBlock(seq, reqProps: reqProps);

    // Di _injectIntoFeatureHurl:
    final blockPattern = RegExp(
      r'# @seq: ' +
          RegExp.escape(seq.sequenceName) +
          r'\b[\s\S]*?(?=\n# @seq: |$)',
    );

    final String updated;
    if (blockPattern.hasMatch(current)) {
      updated = '${current.replaceFirst(blockPattern, newBlock).trim()}\n';
    } else if (current.isEmpty) {
      updated = '$newBlock\n';
    } else {
      updated = '$current\n\n$newBlock\n';
    }

    await _fileService.writeAsString(path: hurlPath, content: updated);
    existed
        ? _reportService.addInjected(hurlPath)
        : _reportService.addCreated(hurlPath);
  }

  // ==================== Removal Helpers ====================

  Future<void> _unjectRouteFromHandler(SequenceParam seq) async {
    final handlerPath = seq.handlerPath;
    if (!await _fileService.exists(handlerPath)) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    var content = await _fileService.readAsString(handlerPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = HandlerRouterVisitor(
      targetClassName: seq.handlerClass,
      targetHandlerMethod: seq.handlerMethodName,
    );
    unit.accept(visitor);

    final routeRange = visitor.targetRouteRange;
    final resolvedPath = visitor.resolvedRoutePath;
    if (routeRange == null || resolvedPath == null) {
      _reportService.addSkipped(handlerPath);
      return;
    }

    // Tentukan HTTP method yang dihapus berdasarkan potongan kode route yang cocok
    final removedSnippet = content.substring(routeRange.offset, routeRange.end);
    final removedMethodMatch = RegExp(
      r'router\.(\w+)\(',
    ).firstMatch(removedSnippet);
    final removedMethodUpper = removedMethodMatch?.group(1)?.toUpperCase();

    final remainingMethods = visitor.activeMethodsForPath
        .where((m) => m != removedMethodUpper)
        .toList();

    final allRange = visitor.existingAllRouteRange;

    // Lakukan edit dari offset terbesar ke terkecil agar offset di atasnya tidak bergeser
    if (allRange != null && allRange.offset > routeRange.offset) {
      if (remainingMethods.isEmpty) {
        content = content.replaceRange(allRange.offset, allRange.end, '');
      } else {
        final updatedAll = HandlerTemplate.buildMethodNotAllowedRoute(
          resolvedPath,
          remainingMethods,
        );
        content = content.replaceRange(
          allRange.offset,
          allRange.end,
          updatedAll.trimLeft(),
        );
      }
      content = content.replaceRange(routeRange.offset, routeRange.end, '');
    } else {
      content = content.replaceRange(routeRange.offset, routeRange.end, '');
      if (allRange != null && allRange.offset < routeRange.offset) {
        if (remainingMethods.isEmpty) {
          content = content.replaceRange(allRange.offset, allRange.end, '');
        } else {
          final updatedAll = HandlerTemplate.buildMethodNotAllowedRoute(
            resolvedPath,
            remainingMethods,
          );
          content = content.replaceRange(
            allRange.offset,
            allRange.end,
            updatedAll.trimLeft(),
          );
        }
      }
    }

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: handlerPath, content: formatted);
    _reportService.addUnjected(handlerPath);
  }

  Future<void> _unjectMethodFromHandler(SequenceParam seq) async {
    await _removeMethodFromFile(
      filePath: seq.handlerPath,
      className: seq.handlerClass,
      methodName: seq.handlerMethodName,
    );
  }

  Future<void> _unjectMethodFromService(SequenceParam seq) async {
    await _removeMethodFromFile(
      filePath: seq.servicePath,
      className: seq.serviceClass,
      methodName: seq.methodCamel,
    );
  }

  Future<void> _unjectMethodFromRepository(SequenceParam seq) async {
    await _removeMethodFromFile(
      filePath: seq.repositoryPath,
      className: seq.repositoryClass,
      methodName: seq.methodCamel,
    );
  }

  Future<void> _removeMethodFromFile({
    required String filePath,
    required String className,
    required String methodName,
  }) async {
    if (!await _fileService.exists(filePath)) {
      _reportService.addSkipped(filePath);
      return;
    }

    var content = await _fileService.readAsString(filePath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = MethodVisitor(
      targetClassName: className,
      targetMethodName: methodName,
    );
    unit.accept(visitor);

    final range = visitor.methodRange;
    if (range == null) {
      _reportService.addSkipped(filePath);
      return;
    }

    content = content.replaceRange(range.offset, range.end, '');

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: filePath, content: formatted);
    _reportService.addUnjected(filePath);
  }

  Future<void> _unjectFromFeatureHurl(SequenceParam seq) async {
    final hurlPath = seq.featureHurlPath;
    if (!await _fileService.exists(hurlPath)) {
      _reportService.addSkipped(hurlPath);
      return;
    }

    final current = await _fileService.readAsString(hurlPath);
    final blockPattern = RegExp(
      r'\n?# @seq: ' +
          RegExp.escape(seq.sequenceName) +
          r'\b[\s\S]*?(?=\n# @seq: |$)',
    );

    if (!blockPattern.hasMatch(current)) {
      _reportService.addSkipped(hurlPath);
      return;
    }

    final cleaned = current.replaceFirst(blockPattern, '').trim();
    await _fileService.writeAsString(
      path: hurlPath,
      content: cleaned.isEmpty ? '' : '$cleaned\n',
    );
    _reportService.addUnjected(hurlPath);
  }
}
