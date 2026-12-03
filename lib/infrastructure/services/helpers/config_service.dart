import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../../../core/constants/cli_info.dart';
import '../../../domain/models/config_model.dart';
import '../../../domain/params/backend_param.dart';
import 'directory_service.dart';
import 'file_service.dart';

class ConfigService {
  final DirectoryService _directoryService;
  final FileService _fileService;

  const ConfigService({
    required DirectoryService directoryService,
    required FileService fileService,
  }) : _directoryService = directoryService,
       _fileService = fileService;

  String get bsdaDirPath =>
      p.join(_directoryService.currentPath, CliInfo.bsdaDirName);
  String get configPath => p.join(bsdaDirPath, CliInfo.configFileName);

  Future<String> get _configContent async {
    return await _fileService.readAsString(configPath);
  }

  Future<BackendParam?> get bsdaWorkspace async {
    final exists = await _fileService.exists(configPath);
    if (exists) {
      final rootPath = _directoryService.currentPath;
      return BackendParam(
        backendName: p.basename(rootPath),
        backendPath: rootPath,
      );
    }
    return null;
  }

  Future<ConfigModel> loadConfig() async {
    final workspace = await bsdaWorkspace;
    if (workspace == null) {
      throw Exception(
        'Not inside an BSDA workspace. File "${CliInfo.bsdaDirName}/${CliInfo.configFileName}" was not found.',
      );
    }

    final yamlMap = loadYaml(await _configContent) as YamlMap?;

    final cliVersion = yamlMap?['bsda_cli']?.toString() ?? '';
    final sdkVersion = yamlMap?['dart_sdk']?.toString() ?? CliInfo.dartSdk;

    return ConfigModel(
      backendName: workspace.backendName,
      backendPath: workspace.backendPath,
      cliVersion: cliVersion,

      dartSdk: sdkVersion,
    );
  }
}
