import 'dart:io';

import 'package:bsda_cli/core/constants/cli_info.dart';
import 'package:bsda_cli/infrastructure/services/helpers/config_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

class _TestDirectoryService extends DirectoryService {
  @override
  final String currentPath;

  _TestDirectoryService(this.currentPath);
}

void main() {
  group('ConfigService', () {
    late Directory tempDir;
    late ConfigService configService;
    final fileService = FileService();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('delux_pos_');
      configService = ConfigService(
        directoryService: _TestDirectoryService(tempDir.path),
        fileService: fileService,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a directory without .bsda/config.yaml, '
        'When bsdaWorkspace and loadConfig are accessed, '
        'Then returns null workspace and throws Exception on loadConfig'
        '', () async {
      expect(await configService.bsdaWorkspace, isNull);
      expect(() => configService.loadConfig(), throwsException);
    });

    test(''
        'Given a valid .bsda/config.yaml in workspace root, '
        'When bsdaWorkspace and loadConfig are called, '
        'Then returns BackendParam and parsed ConfigModel'
        '', () async {
      final cfgPath = p.join(
        tempDir.path,
        CliInfo.bsdaDirName,
        CliInfo.configFileName,
      );
      await fileService.writeAsString(
        path: cfgPath,
        content: '''
name: delux_pos
bsda_cli: "1.0.0"
dart_sdk: ^3.10.0
''',
      );

      final workspace = await configService.bsdaWorkspace;
      final config = await configService.loadConfig();

      expect(workspace, isNotNull);
      expect(workspace!.backendPath, equals(tempDir.path));
      expect(config.cliVersion, equals('1.0.0'));
      expect(config.dartSdk, equals('^3.10.0'));
    });
  });
}
