import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/maintenance/drb_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  group('DrbCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockBuildRunnerService mockBuildRunner;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockBuildRunner = MockBuildRunnerService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);

      final cmd = DrbCommand(
        configService: mockConfig,
        logger: mockLogger,
        directoryService: MockDirectoryService(),
        reportService: MockOperationReportService(),
        buildRunnerService: mockBuildRunner,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given BuildRunnerService succeeds, '
        'When bsda drb runs, '
        'Then completes progress and returns successCode (0)'
        '', () async {
      when(
        () => mockBuildRunner.runBuildRunner(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['drb']);

      expect(exitCode, equals(0));
      verify(
        () => mockBuildRunner.runBuildRunner(
          '/tmp/delux_pos',
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
      verify(
        () => mockProgress.complete('build_runner completed successfully'),
      ).called(1);
    });

    test(''
        'Given BuildRunnerService throws an exception, '
        'When bsda drb runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockBuildRunner.runBuildRunner(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('build_runner error'));

      final exitCode = await runner.run(['drb']);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });
  });
}
