import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;

import '../../core/extensions/version_param_x.dart';
import '../../domain/params/version_param.dart';
import '../templates/version_template.dart';
import '../visitors/server_visitor.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/import_service.dart';
import 'helpers/operation_report_service.dart';

class VersionService {
  final DirectoryService _directoryService;
  final FileService _fileService;
  final ImportService _importService;
  final OperationReportService _reportService;

  const VersionService({
    required DirectoryService directoryService,
    required FileService fileService,
    required ImportService importService,
    required OperationReportService reportService,
  }) : _directoryService = directoryService,
       _fileService = fileService,
       _importService = importService,
       _reportService = reportService;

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
}
