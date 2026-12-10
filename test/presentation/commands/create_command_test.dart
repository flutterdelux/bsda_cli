import 'package:args/command_runner.dart';
import 'package:bsda_cli/presentation/commands/create_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('CreateCommand', () {
    late MockBackendService mockBackendService;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockOperationReportService mockReport;
    late MockDirectoryService mockDir;
    late CommandRunner<int> runner;

    setUp(() {
      mockBackendService = MockBackendService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockReport = MockOperationReportService();
      mockDir = MockDirectoryService();

      when(() => mockDir.currentPath).thenReturn('/tmp/projects');
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Report'));

      final cmd = CreateCommand(
        backendService: mockBackendService,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given missing backend name argument, '
        'When bsda create runs, '
        'Then throws UsageException'
        '', () async {
      expect(() => runner.run(['create']), throwsA(isA<UsageException>()));
    });

    test(''
        'Given more than one positional argument, '
        'When bsda create runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run(['create', 'app_one', 'app_two']);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
    });

    test(''
        'Given target backend directory already exists, '
        'When bsda create runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      when(
        () => mockDir.exists('/tmp/projects/delux_pos'),
      ).thenAnswer((_) async => true);

      final exitCode = await runner.run(['create', 'delux_pos']);

      expect(exitCode, equals(64));
      verify(
        () => mockLogger.error(
          'Backend already exists at /tmp/projects/delux_pos.',
        ),
      ).called(1);
    });

    test(''
        'Given valid backend name and BackendService succeeds, '
        'When bsda create runs, '
        'Then generates backend, completes progress, and returns 0'
        '', () async {
      when(
        () => mockDir.exists('/tmp/projects/delux_pos'),
      ).thenAnswer((_) async => false);
      when(
        () => mockBackendService.generate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'create',
        'delux_pos',
        '--roles',
        'admin,user',
        '--drb',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockBackendService.generate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
      verify(
        () =>
            mockProgress.complete('Backend "delux_pos" created successfully!'),
      ).called(1);
    });

    test(''
        'Given BackendService throws an exception, '
        'When bsda create runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockDir.exists('/tmp/projects/delux_pos'),
      ).thenAnswer((_) async => false);
      when(
        () => mockBackendService.generate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('Mason error'));

      final exitCode = await runner.run(['create', 'delux_pos']);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });
  });
}
