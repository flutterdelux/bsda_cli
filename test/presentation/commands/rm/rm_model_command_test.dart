import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_model_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RmModelCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockOperationReportService mockReport;
    late MockModelService mockModelService;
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
      mockModelService = MockModelService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockDir.exists(any())).thenAnswer((_) async => true);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Model Removal Summary'));

      final cmd = RmModelCommand(
        modelService: mockModelService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given missing --model option, '
        'When RmModelCommand runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run(['model', '--ver', 'v1', '-f', 'note']);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
    });

    test(''
        'Given valid --model option and ModelService.remove succeeds, '
        'When RmModelCommand runs, '
        'Then removes model and returns successCode (0)'
        '', () async {
      when(
        () => mockModelService.remove(
          model: any(named: 'model'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'model',
        '--ver',
        'v1',
        '-f',
        'note',
        '--model',
        'note',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete('Model "note" removed successfully!'),
      ).called(1);
    });
  });
}
