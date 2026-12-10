import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/run_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RunCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockRunService mockRunService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockRunService = MockRunService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);

      final cmd = RunCommand(
        runService: mockRunService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: MockDirectoryService(),
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given unexpected positional arguments, '
        'When bsda run executes, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run(['run', 'extra']);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error('Invalid command.')).called(1);
    });

    test(''
        'Given RunService succeeds, '
        'When bsda run executes, '
        'Then returns successCode (0)'
        '', () async {
      when(() => mockRunService.runScript(workspace)).thenAnswer((_) async {});

      final exitCode = await runner.run(['run']);

      expect(exitCode, equals(0));
      verify(() => mockRunService.runScript(workspace)).called(1);
    });

    test(''
        'Given RunService throws an exception, '
        'When bsda run executes, '
        'Then strips Exception prefix, logs error, and returns errorSystem (1)'
        '', () async {
      when(
        () => mockRunService.runScript(workspace),
      ).thenThrow(Exception('Missing .bsda/run.sh'));

      final exitCode = await runner.run(['run']);

      expect(exitCode, equals(1));
      verify(() => mockLogger.error('Missing .bsda/run.sh')).called(1);
    });
  });
}
