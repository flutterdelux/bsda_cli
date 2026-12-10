import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_sequence_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RmSequenceCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockOperationReportService mockReport;
    late MockSequenceService mockSequenceService;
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
      mockSequenceService = MockSequenceService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockDir.exists(any())).thenAnswer((_) async => true);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Sequence Removal Summary'));

      final cmd = RmSequenceCommand(
        sequenceService: mockSequenceService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given missing --seq option, '
        'When RmSequenceCommand runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run([
        'sequence',
        '--ver',
        'v1',
        '-f',
        'note',
      ]);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
    });

    test(''
        'Given valid --seq option and SequenceService.remove succeeds, '
        'When RmSequenceCommand runs, '
        'Then removes sequence and returns successCode (0)'
        '', () async {
      when(
        () => mockSequenceService.remove(
          sequence: any(named: 'sequence'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'sequence',
        '--ver',
        'v1',
        '-f',
        'note',
        '--seq',
        'create_note',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete(
          'Sequence "create_note" removed successfully!',
        ),
      ).called(1);
    });
  });
}
