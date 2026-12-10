import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/presentation/commands/wrapper/version_gate_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

class _DummyVersionGateCommand extends VersionGateCommand {
  @override
  final bool versionShouldExists;
  VersionParam? resolvedVersion;

  _DummyVersionGateCommand({
    required this.versionShouldExists,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  });

  @override
  String get name => 'vgate';

  @override
  String get description => 'Version gate test command';

  @override
  Future<int> handleVersionGate(VersionParam version) async {
    resolvedVersion = version;
    return successCode;
  }
}

void main() {
  group('VersionGateCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockDirectoryService mockDir;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockDir = MockDirectoryService();
      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
    });

    CommandRunner<int> buildRunner(_DummyVersionGateCommand cmd) =>
        CommandRunner<int>('bsda', 'test')..addCommand(cmd);

    test(''
        'Given versionShouldExists is true and version directory is missing, '
        'When command runs, '
        'Then returns errorUsage (64)'
        '', () async {
      when(() => mockDir.exists(any())).thenAnswer((_) async => false);
      final cmd = _DummyVersionGateCommand(
        versionShouldExists: true,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: mockDir,
      );

      final exitCode = await buildRunner(cmd).run(['vgate', '--ver', 'v1']);

      expect(exitCode, equals(64));
      expect(cmd.resolvedVersion, isNull);
    });

    test(''
        'Given versionShouldExists is false and version directory already exists, '
        'When command runs, '
        'Then returns errorUsage (64)'
        '', () async {
      when(() => mockDir.exists(any())).thenAnswer((_) async => true);
      final cmd = _DummyVersionGateCommand(
        versionShouldExists: false,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: mockDir,
      );

      final exitCode = await buildRunner(cmd).run(['vgate', '--ver', 'v1']);

      expect(exitCode, equals(64));
      expect(cmd.resolvedVersion, isNull);
    });

    test(''
        'Given versionShouldExists matches directory state, '
        'When command runs, '
        'Then passes resolved VersionParam to handleVersionGate'
        '', () async {
      when(() => mockDir.exists(any())).thenAnswer((_) async => false);
      final cmd = _DummyVersionGateCommand(
        versionShouldExists: false,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: mockDir,
      );

      final exitCode = await buildRunner(cmd).run(['vgate', '--ver', 'v1']);

      expect(exitCode, equals(0));
      expect(cmd.resolvedVersion?.versionName, equals('v1'));
    });
  });
}
