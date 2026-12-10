import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_model_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('GenModelCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockFileService mockFile;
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
      mockFile = MockFileService();
      mockReport = MockOperationReportService();
      mockModelService = MockModelService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(
        () => mockDir.exists('/tmp/delux_pos/lib/src/v1'),
      ).thenAnswer((_) async => true);
      when(
        () => mockDir.exists('/tmp/delux_pos/lib/src/v1/note'),
      ).thenAnswer((_) async => true);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Model Summary'));

      final cmd = GenModelCommand(
        modelService: mockModelService,
        fileService: mockFile,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given model file already exists on disk, '
        'When GenModelCommand runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      when(() => mockFile.exists(any())).thenAnswer((_) async => true);

      final exitCode = await runner.run([
        'model',
        '--ver',
        'v1',
        '-f',
        'note',
        '--model',
        'note',
        '-p',
        'int:id',
      ]);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
    });

    test(''
        'Given valid model options and ModelService succeeds, '
        'When GenModelCommand runs, '
        'Then generates model and returns successCode (0)'
        '', () async {
      when(() => mockFile.exists(any())).thenAnswer((_) async => false);
      when(
        () => mockModelService.generate(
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
        '-p',
        'int:id',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete('Model "note" successfully generated!'),
      ).called(1);
    });
  });
}
