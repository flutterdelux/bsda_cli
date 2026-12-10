import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_feature_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RmFeatureCommand', () {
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
      when(() => mockDir.exists(any())).thenAnswer((_) async => true);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Feature Removal Summary'));

      final cmd = RmFeatureCommand(
        featureService: mockFeatureService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given FeatureService.remove succeeds, '
        'When RmFeatureCommand runs, '
        'Then removes feature and returns successCode (0)'
        '', () async {
      when(
        () => mockFeatureService.remove(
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
        () => mockProgress.complete('Feature "note" removed successfully!'),
      ).called(1);
    });

    test(''
        'Given FeatureService.remove throws an exception, '
        'When RmFeatureCommand runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockFeatureService.remove(
          feature: any(named: 'feature'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('Unwire error'));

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
