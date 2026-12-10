import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_migration_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('GenMigrationCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockOperationReportService mockReport;
    late MockMigrationService mockMigrationService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockReport = MockOperationReportService();
      mockMigrationService = MockMigrationService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Migration Summary'));

      final cmd = GenMigrationCommand(
        migrationService: mockMigrationService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: MockDirectoryService(),
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given invalid migration name format, '
        'When GenMigrationCommand runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run(['migration', '-m', 'InvalidName']);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
    });

    test(''
        'Given valid migration name and MigrationService succeeds, '
        'When GenMigrationCommand runs, '
        'Then generates migration and returns successCode (0)'
        '', () async {
      when(
        () => mockMigrationService.generate(
          migration: any(named: 'migration'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => '20261210_create_notes.sql');

      final exitCode = await runner.run(['migration', '-m', 'create_notes']);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete(
          'Migration "20261210_create_notes.sql" generated successfully!',
        ),
      ).called(1);
    });
  });
}
