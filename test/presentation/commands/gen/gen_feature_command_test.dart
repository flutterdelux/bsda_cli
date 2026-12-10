import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_feature_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('GenFeatureCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockOperationReportService mockReport;
    late MockFeatureService mockFeatureService;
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
      mockFeatureService = MockFeatureService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(
        () => mockDir.exists('/tmp/delux_pos/lib/src/v1'),
      ).thenAnswer((_) async => true);
      when(
        () => mockDir.exists('/tmp/delux_pos/lib/src/v1/note'),
      ).thenAnswer((_) async => false);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Feature Summary'));

      final cmd = GenFeatureCommand(
        featureService: mockFeatureService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given FeatureService succeeds, '
        'When GenFeatureCommand runs, '
        'Then generates feature and returns successCode (0)'
        '', () async {
      when(
        () => mockFeatureService.generate(
          feature: any(named: 'feature'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'feature',
        '--ver',
        'v1',
        '-f',
        'note',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete('Feature "note" generated successfully!'),
      ).called(1);
    });

    test(''
        'Given FeatureService throws an exception, '
        'When GenFeatureCommand runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockFeatureService.generate(
          feature: any(named: 'feature'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('Feature write error'));

      final exitCode = await runner.run([
        'feature',
        '--ver',
        'v1',
        '-f',
        'note',
      ]);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });
  });
}
