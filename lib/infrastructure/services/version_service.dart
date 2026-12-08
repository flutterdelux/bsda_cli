import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:dart_style/dart_style.dart';
import 'package:path/path.dart' as p;

import '../../core/constants/cli_info.dart';
import '../../core/extensions/backend_param_x.dart';
import '../../core/extensions/version_param_x.dart';
import '../../domain/params/version_param.dart';
import '../templates/version_template.dart';
import '../visitors/server_visitor.dart';
import '../visitors/version_wiring_visitor.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/import_service.dart';
import 'helpers/operation_report_service.dart';
import 'maintenance/fix_import_service.dart';

class VersionService {
  final DirectoryService _directoryService;
  final FileService _fileService;
  final ImportService _importService;
  final OperationReportService _reportService;
  final FixImportService _fixImportService;

  const VersionService({
    required DirectoryService directoryService,
    required FileService fileService,
    required ImportService importService,
    required OperationReportService reportService,
    required FixImportService fixImportService,
  }) : _directoryService = directoryService,
       _fileService = fileService,
       _importService = importService,
       _reportService = reportService,
       _fixImportService = fixImportService;

  Future<void> generate({
    required VersionParam version,
    required Function(String) onProgress,
  }) async {
    onProgress('Creating version directory "${version.versionName}"...');
    await _directoryService.create(version.versionPath);
    _reportService.addCreated(version.versionPath);

    onProgress(
      'Creating ${version.versionName} injection, router & barrel files...',
    );
    await _fileService.writeAsString(
      path: version.injectionPath,
      content: VersionTemplate.buildInjection(version),
    );
    _reportService.addCreated(version.injectionPath);

    await _fileService.writeAsString(
      path: version.routerPath,
      content: VersionTemplate.buildRouter(version),
    );
    _reportService.addCreated(version.routerPath);

    await _fileService.writeAsString(
      path: version.barrelPath,
      content: VersionTemplate.buildBarrel(version),
    );
    _reportService.addCreated(version.barrelPath);

    onProgress('Wiring ${version.versionName} into bin/server.dart...');
    await _injectIntoServer(version);
  }

  Future<void> remove({
    required VersionParam version,
    required Function(String) onProgress,
  }) async {
    onProgress('Unjecting ${version.versionName} from bin/server.dart...');
    await _unjectFromServer(version);

    await _fixImportService.fixImport(
      version.backendPath,
      onProgress: onProgress,
    );

    onProgress('Deleting version directory "${version.versionName}"...');
    await _removeVersionDirectory(version);

    onProgress('Deleting hurl version directory...');
    await _removeHurlVersionDirectory(version);
  }

  // ============= Generation Helper ==================

  Future<void> _injectIntoServer(VersionParam version) async {
    final serverPath = p.join(version.backendPath, 'bin', 'server.dart');
    if (!await _fileService.exists(serverPath)) return;

    final vLower = version.versionName.toLowerCase();
    final vUpper = version.versionName.toUpperCase();

    // 1. Inject & sort import via ImportService
    await _importService.injectImport(
      path: serverPath,
      imports: {
        "import 'package:${version.backendName}/src/$vLower/$vLower.dart';",
      },
    );

    // 2. Inject DI registration & route mount via ServerVisitor
    String content = await _fileService.readAsString(serverPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;
    final visitor = ServerVisitor();
    unit.accept(visitor);

    final diCallLine = '  register${vUpper}Dependencies();';
    final mountLine =
        "  rootRouter.mount('/api/$vLower', ${vUpper}Router().router.call);";

    final insertions = <({int offset, String code})>[];

    if (!content.contains(diCallLine) &&
        visitor.setupGlobalDiEndOffset != null) {
      insertions.add((
        offset: visitor.setupGlobalDiEndOffset!,
        code: '\n$diCallLine',
      ));
    }

    if (!content.contains(mountLine) &&
        visitor.lastRootRouterStatementEndOffset != null) {
      insertions.add((
        offset: visitor.lastRootRouterStatementEndOffset!,
        code: '\n$mountLine',
      ));
    }

    if (insertions.isNotEmpty) {
      // Urutkan dari offset terbesar ke terkecil agar indeks tidak bergeser
      insertions.sort((a, b) => b.offset.compareTo(a.offset));
      for (final item in insertions) {
        content = content.replaceRange(item.offset, item.offset, item.code);
      }
      await _fileService.writeAsString(path: serverPath, content: content);
    }

    _reportService.addInjected(serverPath);
  }

  // ==================== Removal Helpers ====================

  Future<void> _unjectFromServer(VersionParam version) async {
    final serverPath = p.join(version.serverPath);
    if (!await _fileService.exists(serverPath)) {
      _reportService.addSkipped(serverPath);
      return;
    }

    var content = await _fileService.readAsString(serverPath);
    final unit = parseString(content: content, throwIfDiagnostics: false).unit;

    final visitor = VersionWiringVisitor(
      versionUpper: version.versionName.toUpperCase(),
      versionLower: version.versionName.toLowerCase(),
    );
    unit.accept(visitor);

    if (visitor.statementRanges.isEmpty) {
      _reportService.addSkipped(serverPath);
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
    await _fileService.writeAsString(path: serverPath, content: formatted);
    _reportService.addUnjected(serverPath);
  }

  Future<void> _removeVersionDirectory(VersionParam version) async {
    final versionDir = version.versionPath;
    if (!await _directoryService.exists(versionDir)) {
      _reportService.addSkipped(versionDir);
      return;
    }

    await _directoryService.delete(versionDir, recursive: true);
    _reportService.addRemoved(versionDir);
  }

  Future<void> _removeHurlVersionDirectory(VersionParam version) async {
    final path = version.versionHurlPath;
    if (!await _directoryService.exists(path)) {
      _reportService.addSkipped(path);
      return;
    }

    await _directoryService.delete(path);
    _reportService.addRemoved(path);
  }
}
