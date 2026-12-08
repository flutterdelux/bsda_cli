import 'package:path/path.dart' as p;

import '../../core/constants/cli_info.dart';
import '../../core/extensions/backend_param_x.dart';
import '../../domain/params/backend_param.dart';
import '../bundles/backend_bundle.dart';
import '../templates/config_template.dart';
import '../text_modifiers/string_extension.dart';
import 'helpers/directory_service.dart';
import 'helpers/file_service.dart';
import 'helpers/mason_generator_service.dart';
import 'helpers/operation_report_service.dart';
import 'helpers/process_service.dart';
import 'maintenance/build_runner_service.dart';

class BackendService {
  final ProcessService _processService;
  final OperationReportService _reportService;
  final DirectoryService _directoryService;
  final FileService _fileService;
  final MasonGeneratorService _generatorService;
  final BuildRunnerService _buildRunnerService;

  static const _dependencies = [
    'get_it',
    'bcrypt',
    'collection',
    'crypto',
    'dart_jsonwebtoken',
    'freezed_annotation:"^3.1.0"',
    'json_annotation:"^4.12.0"',
    'http',
    'path',
    'postgres',
    'shelf',
    'shelf_cors_headers',
    'shelf_multipart',
    'shelf_router',
    'shelf_static',
    'uuid',
    'logging',
  ];

  static const _devDependencies = [
    'dev:lints',
    'dev:build_runner:"^2.15.1"',
    'dev:freezed:"^3.2.5"',
    'dev:json_serializable:"^6.14.1"',
    'dev:source_helper:"<1.4.0"',
  ];

  const BackendService({
    required ProcessService processService,
    required OperationReportService reportService,
    required DirectoryService directoryService,
    required FileService fileService,
    required MasonGeneratorService generatorService,
    required BuildRunnerService buildRunnerService,
  }) : _processService = processService,
       _reportService = reportService,
       _directoryService = directoryService,
       _fileService = fileService,
       _generatorService = generatorService,
       _buildRunnerService = buildRunnerService;

  Future<void> generate({
    required BackendParam backend,
    required Function(String) onProgress,
  }) async {
    onProgress(
      'Running dart create (server-shelf) for "${backend.backendName}"...',
    );
    await _createShelfProject(backend);

    onProgress('Removing test dir...');
    await _directoryService.delete(p.join(backend.backendPath, 'test'));

    onProgress('Creating ${CliInfo.bsdaDirName} directory...');
    await _createBsdaDirectory(backend);

    onProgress('Generating ${backend.relativeConfigPath} configuration...');
    await _createConfigYaml(backend);

    onProgress('Creating run file...');
    await _createRunFile(backend);

    onProgress('Copying shared bundle...');
    await _copySharedBundle(backend);

    onProgress('Updating root .gitignore...');
    await _updateGitignore(backend.backendPath);

    onProgress('Installing backend package dependencies...');
    await _installDependencies(backend);

    if (backend.withDrb) {
      onProgress('Running build_runner...');
      await _buildRunnerService.runBuildRunner(
        backend.backendPath,
        onProgress: onProgress,
      );
    }
  }

  // ================= Gen Backend Helper ========================

  Future<void> _createShelfProject(BackendParam backend) async {
    await _processService.run('dart', [
      'create',
      '-t',
      'server-shelf',
      '--no-pub',
      backend.backendName,
    ], p.dirname(backend.backendPath));
    _reportService.addCreated(backend.backendPath);
  }

  Future<void> _createBsdaDirectory(BackendParam backend) async {
    final bsdaDir = p.join(backend.backendPath, CliInfo.bsdaDirName);
    await _directoryService.create(bsdaDir);
    _reportService.addCreated(bsdaDir);
  }

  Future<void> _createConfigYaml(BackendParam backend) async {
    final path = backend.configPath;
    final content = ConfigTemplate.buildConfig(
      backendName: backend.backendName,
    );

    await _fileService.writeAsString(path: path, content: content);
    _reportService.addCreated(path);
  }

  Future<void> _createRunFile(BackendParam backend) async {
    final path = backend.runPath;
    final content = backend.withExample
        ? ConfigTemplate.buildRunExample(backend)
        : ConfigTemplate.buildRun(backend);

    await _fileService.writeAsString(path: path, content: content);
    _reportService.addCreated(path);
  }

  Future<void> _updateGitignore(String rootPath) async {
    final gitignorePath = p.join(rootPath, '.gitignore');
    final entriesToIgnore = ['${CliInfo.bsdaDirName}/run.sh', '.env'];

    if (!await _fileService.exists(gitignorePath)) {
      final initialContent = [
        '# BSDA Config',
        ...entriesToIgnore,
        '',
      ].join('\n');
      await _fileService.writeAsString(
        path: gitignorePath,
        content: initialContent,
      );
      _reportService.addCreated(gitignorePath);
      return;
    }

    final currentContent = await _fileService.readAsString(gitignorePath);
    final existingLines = currentContent
        .split('\n')
        .map((line) => line.trim())
        .toSet();

    final missingEntries = entriesToIgnore
        .where((entry) => !existingLines.contains(entry))
        .toList();

    if (missingEntries.isEmpty) return;

    final buffer = StringBuffer(currentContent);
    if (!currentContent.endsWith('\n')) {
      buffer.writeln();
    }
    buffer.writeln('\n# BSDA Config');
    for (final entry in missingEntries) {
      buffer.writeln(entry);
    }

    await _fileService.writeAsString(
      path: gitignorePath,
      content: buffer.toString(),
    );
    _reportService.addInjected(gitignorePath);
  }

  Future<void> _installDependencies(BackendParam backend) async {
    if (_dependencies.isNotEmpty) {
      await _processService.run('dart', [
        'pub',
        'add',
        ..._dependencies,
      ], backend.backendPath);
    }

    if (_devDependencies.isNotEmpty) {
      await _processService.run('dart', [
        'pub',
        'add',
        ..._devDependencies,
      ], backend.backendPath);
    }
  }

  Future<void> _copySharedBundle(BackendParam backend) async {
    final roleEntries =
        '${backend.roles.map((r) => "${r.camelCase}('${r.snakeCase.toUpperCase()}')").join(',\n  ')};';

    final roleGetters = backend.roles
        .map(
          (r) =>
              '\n  bool get is${r.pascalCase} => this == UserRole.${r.camelCase};',
        )
        .join('\n');

    await _generatorService.generate(
      bundle: backendBundle,
      targetPath: backend.backendPath,
      vars: {
        'backend_name': backend.backendName,
        'role_entries': roleEntries,
        'role_getters': roleGetters,
      },
    );
  }
}
