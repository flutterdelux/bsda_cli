import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/maintenance/fix_import_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  group('FixImportCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockFixImportService mockFixImport;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockFixImport = MockFixImportService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);

      final cmd = FixImportCommand(
        configService: mockConfig,
        logger: mockLogger,
        directoryService: MockDirectoryService(),
        reportService: MockOperationReportService(),
        fixImportService: mockFixImport,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given FixImportService succeeds, '
        'When bsda fix-import runs, '
        'Then completes progress and returns successCode (0)'
        '', () async {
      when(
        () => mockFixImport.fixImport(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['fix-import']);

      expect(exitCode, equals(0));
      verify(
        () => mockFixImport.fixImport(
          '/tmp/delux_pos',
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
      verify(
        () => mockProgress.complete('Imports successfully fixed'),
      ).called(1);
    });

    test(''
        'Given FixImportService throws an exception, '
        'When bsda fix-import runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockFixImport.fixImport(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('dart fix error'));

      final exitCode = await runner.run(['fix-import']);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });
  });
}
