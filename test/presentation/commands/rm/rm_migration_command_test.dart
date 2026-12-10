import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_migration_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RmMigrationCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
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
      mockMigrationService = MockMigrationService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);

      final cmd = RmMigrationCommand(
        migrationService: mockMigrationService,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: MockDirectoryService(),
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given missing -m option, '
        'When RmMigrationCommand runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run(['migration']);

      expect(exitCode, equals(64));
      verify(
        () => mockLogger.error('Migration path or filename is required.'),
      ).called(1);
    });

    test(''
        'Given valid -m target and MigrationService.remove succeeds, '
        'When RmMigrationCommand runs, '
        'Then removes migration and returns successCode (0)'
        '', () async {
      when(
        () => mockMigrationService.remove(
          backend: any(named: 'backend'),
          target: any(named: 'target'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'migration',
        '-m',
        'migrations/20261210_create_notes.sql',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete('Migration removal completed!'),
      ).called(1);
    });

    test(''
        'Given MigrationService.remove throws StateError (already applied), '
        'When RmMigrationCommand runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockMigrationService.remove(
          backend: any(named: 'backend'),
          target: any(named: 'target'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(StateError('Migration already applied'));

      final exitCode = await runner.run([
        'migration',
        '-m',
        '20261210_create_notes.sql',
      ]);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });
  });
}
