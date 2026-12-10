import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_version_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RmVersionCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockOperationReportService mockReport;
    late MockVersionService mockVersionService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockDir = MockDirectoryService();
      mockReport = MockOperationReportService();
      mockVersionService = MockVersionService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockDir.exists(any())).thenAnswer((_) async => true);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Version Removal Summary'));

      final cmd = RmVersionCommand(
        versionService: mockVersionService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given VersionService.remove succeeds, '
        'When RmVersionCommand runs, '
        'Then removes version and returns successCode (0)'
        '', () async {
      when(
        () => mockVersionService.remove(
          version: any(named: 'version'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['version', '--ver', 'v1']);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete('API version "v1" removed successfully!'),
      ).called(1);
    });

    test(''
        'Given VersionService.remove throws an exception, '
        'When RmVersionCommand runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockVersionService.remove(
          version: any(named: 'version'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('Delete failed'));

      final exitCode = await runner.run(['version', '--ver', 'v1']);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });
  });
}
