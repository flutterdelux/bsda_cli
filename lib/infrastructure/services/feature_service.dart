import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:dart_style/dart_style.dart';

import 'package:path/path.dart' as p;

import '../../core/constants/cli_info.dart';
import '../../core/extensions/feature_param_x.dart';
import '../../core/extensions/version_param_x.dart';
import '../../domain/params/feature_param.dart';
import '../templates/handler/handler_template.dart';
import '../templates/repository/repo_template.dart';
import '../templates/service/service_template.dart';
import '../text_modifiers/string_extension.dart';
import '../visitors/feature_wiring_visitor.dart';
import '../visitors/version_injection_visitor.dart';
import '../visitors/version_router_visitor.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/import_service.dart';
import 'helpers/operation_report_service.dart';
import 'maintenance/fix_import_service.dart';

class FeatureService {
  final FileService _fileService;
  final ImportService _importService;
  final OperationReportService _reportService;
  final FixImportService _fixImportService;
  final DirectoryService _directoryService;

  const FeatureService({
    required FileService fileService,
    required ImportService importService,
    required OperationReportService reportService,
    required FixImportService fixImportService,
    required DirectoryService directoryService,
  }) : _fileService = fileService,
       _importService = importService,
       _reportService = reportService,
       _fixImportService = fixImportService,
       _directoryService = directoryService;

  Future<void> generate({
    required FeatureParam feature,
    required Function(String) onProgress,
  }) async {
    onProgress('Generating repository, service, and handler...');
    await _createSkeletonFiles(feature);

    onProgress('Injecting to version DI...');
    await _injectIntoVersionInjection(feature);

    onProgress('Injecting to version router...');
    await _injectIntoVersionRouter(feature);

    onProgress('Creating hurl file...');
    await _createHurlFile(feature);
  }

  Future<void> remove({
    required FeatureParam feature,
    required Function(String) onProgress,
  }) async {
    onProgress('Unjecting feature wiring from version DI...');
    await _unjectWiringFromVersionInjection(feature);

    onProgress('Unjecting feature mount from version router...');
    await _unjectWiringFromVersionRouter(feature);

    await _fixImportService.fixImport(
      feature.backendPath,
      onProgress: onProgress,
    );

    onProgress('Deleting feature directory "${feature.featureName}"...');
    await _removeFeatureDirectory(feature);

    onProgress('Deleting hurl file...');
    await _removeHurlFile(feature);
  }

  // ==================== Generation Helpers ====================

  Future<void> _createSkeletonFiles(FeatureParam feature) async {
    final repoPath = feature.repositoryPath;
    await _fileService.writeAsString(
      path: repoPath,
      content: RepoTemplate.buildSkeleton(feature),
    );
    _reportService.addCreated(repoPath);

    final servicePath = feature.servicePath;
    await _fileService.writeAsString(
      path: servicePath,
      content: ServiceTemplate.buildSkeleton(feature),
    );
    _reportService.addCreated(servicePath);

    final handlerPath = feature.handlerPath;
    await _fileService.writeAsString(
      path: handlerPath,
      content: HandlerTemplate.buildSkeleton(feature),
    );
    _reportService.addCreated(handlerPath);
  }

  Future<void> _injectIntoVersionInjection(FeatureParam feature) async {
    final injectionPath = feature.injectionPath;
    if (!await _fileService.exists(injectionPath)) {
      _reportService.addSkipped(injectionPath);
      return;
    }

    final nameSnake = feature.featureName;
    final namePascal = nameSnake.pascalCase;
    final vLower = feature.versionName.toLowerCase();
    final vUpper = feature.versionName.toUpperCase();

    final initialContent = await _fileService.readAsString(injectionPath);

    final repoType = '${namePascal}Repository';
    final serviceType = '${namePascal}Service';
    final handlerType = '${namePascal}Handler';

    final hasRepo = initialContent.contains('registerLazySingleton<$repoType>');
    final hasService = initialContent.contains(
      'registerLazySingleton<$serviceType>',
    );
    final hasHandler = initialContent.contains(
      'registerLazySingleton<$handlerType>',
    );

    // Jika ketiganya sudah terdaftar, langsung skip
    if (hasRepo && hasService && hasHandler) {
      _reportService.addSkipped(injectionPath);
      return;
    }

    // Inject hanya import untuk layer yang belum terdaftar
    final importsToInject = <String>{
      if (!hasRepo)
        "import '${p.relative(feature.repositoryPath, from: p.dirname(injectionPath))}';",
      if (!hasService)
        "import '${p.relative(feature.servicePath, from: p.dirname(injectionPath))}';",
      if (!hasHandler)
        "import '${p.relative(feature.handlerPath, from: p.dirname(injectionPath))}';",
    };

    await _importService.injectImport(
      path: injectionPath,
      imports: importsToInject,
    );

    // Rangkai hanya blok DI yang belum ada
    final diBuffer = StringBuffer();
    if (!hasRepo) {
      diBuffer.writeln('''
  sl.registerLazySingleton<$repoType>(
    () => $repoType(sl()),
    instanceName: '$vLower',
  );''');
    }
    if (!hasService) {
      diBuffer.writeln('''
  sl.registerLazySingleton<$serviceType>(
    () => $serviceType(sl(instanceName: '$vLower')),
    instanceName: '$vLower',
  );''');
    }
    if (!hasHandler) {
      diBuffer.writeln('''
  sl.registerLazySingleton<$handlerType>(
    () => $handlerType(sl(instanceName: '$vLower')),
    instanceName: '$vLower',
  );''');
    }

    String content = await _fileService.readAsString(injectionPath);
    final fnName = 'register${vUpper}Dependencies';

    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = VersionInjectionVisitor(targetFunctionName: fnName);
    unit.accept(visitor);

    if (visitor.bodyCloseBracketOffset == null) {
      _reportService.addSkipped(injectionPath);
      return;
    }

    content = content.replaceRange(
      visitor.bodyCloseBracketOffset!,
      visitor.bodyCloseBracketOffset!,
      diBuffer.toString(),
    );
    final formatter = DartFormatter(languageVersion: CliInfo.dartVersion);
    final formattedContent = formatter.format(content);
    await _fileService.writeAsString(
      path: injectionPath,
      content: formattedContent,
    );
    _reportService.addInjected(injectionPath);
  }

  Future<void> _injectIntoVersionRouter(FeatureParam feature) async {
    final routerPath = feature.routerPath;
    if (!await _fileService.exists(routerPath)) {
      _reportService.addSkipped(routerPath);
      return;
    }

    await _importService.injectImport(
      path: routerPath,
      imports: {
        "import '${p.relative(feature.handlerPath, from: p.dirname(routerPath))}';",
      },
    );

    final nameSnake = feature.featureName;
    final namePascal = nameSnake.pascalCase;
    final vLower = feature.versionName.toLowerCase();
    final vUpper = feature.versionName.toUpperCase();

    String content = await _fileService.readAsString(routerPath);
    if (content.contains('sl<${namePascal}Handler>')) {
      _reportService.addSkipped(routerPath);
      return;
    }

    final className = '${vUpper}Router';
    final mountLine =
        "    router.mount('/', sl<${namePascal}Handler>(instanceName: '$vLower').router.call);\n\n";

    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = VersionRouterVisitor(targetClassName: className);
    unit.accept(visitor);

    if (visitor.returnRouterOffset == null) {
      _reportService.addSkipped(routerPath);
      return;
    }

    content = content.replaceRange(
      visitor.returnRouterOffset!,
      visitor.returnRouterOffset!,
      mountLine,
    );
    final formatter = DartFormatter(languageVersion: CliInfo.dartVersion);
    final formattedContent = formatter.format(content);
    await _fileService.writeAsString(
      path: routerPath,
      content: formattedContent,
    );
    _reportService.addInjected(routerPath);
  }

  Future<void> _createHurlFile(FeatureParam feature) async {
    final path = feature.featureHurlPath;
    if (await _fileService.exists(path)) {
      _reportService.addSkipped(path);
      return;
    }
    await _fileService.create(path);
    _reportService.addCreated(path);
  }

  // ==================== Removal Helpers ====================

  Future<void> _unjectWiringFromVersionInjection(FeatureParam feature) async {
    final injectionPath = feature.injectionPath;
    if (!await _fileService.exists(injectionPath)) {
      _reportService.addSkipped(injectionPath);
      return;
    }

    var content = await _fileService.readAsString(injectionPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;

    final visitor = FeatureWiringVisitor(
      targetTypeNames: {
        feature.repositoryClass,
        feature.serviceClass,
        feature.handlerClass,
      },
    );
    unit.accept(visitor);

    if (visitor.statementRanges.isEmpty) {
      _reportService.addSkipped(injectionPath);
      return;
    }

    // Hapus dari offset terbesar ke terkecil agar offset di atasnya tidak bergeser
    final sortedRanges = [...visitor.statementRanges]
      ..sort((a, b) => b.offset.compareTo(a.offset));

    for (final range in sortedRanges) {
      content = content.replaceRange(range.offset, range.end, '');
    }

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: injectionPath, content: formatted);
    _reportService.addUnjected(injectionPath);
  }

  Future<void> _unjectWiringFromVersionRouter(FeatureParam feature) async {
    final routerPath = feature.routerPath;
    if (!await _fileService.exists(routerPath)) {
      _reportService.addSkipped(routerPath);
      return;
    }

    final namePascal = feature.featureName.pascalCase;
    var content = await _fileService.readAsString(routerPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;

    final visitor = FeatureWiringVisitor(
      targetTypeNames: {'${namePascal}Handler'},
    );
    unit.accept(visitor);

    if (visitor.statementRanges.isEmpty) {
      _reportService.addSkipped(routerPath);
      return;
    }

    final sortedRanges = [...visitor.statementRanges]
      ..sort((a, b) => b.offset.compareTo(a.offset));

    for (final range in sortedRanges) {
      content = content.replaceRange(range.offset, range.end, '');
    }

    final formatted = DartFormatter(
      languageVersion: CliInfo.dartVersion,
    ).format(content);
    await _fileService.writeAsString(path: routerPath, content: formatted);
    _reportService.addUnjected(routerPath);
  }

  Future<void> _removeFeatureDirectory(FeatureParam feature) async {
    final featureDir = feature.featurePath;
    if (!await _directoryService.exists(featureDir)) {
      _reportService.addSkipped(featureDir);
      return;
    }

    await _directoryService.delete(featureDir, recursive: true);
    _reportService.addRemoved(featureDir);
  }

  Future<void> _removeHurlFile(FeatureParam feature) async {
    final path = feature.featureHurlPath;
    if (!await _fileService.exists(path)) {
      _reportService.addSkipped(path);
      return;
    }
    await _fileService.delete(path);
    _reportService.addRemoved(path);
  }
}
