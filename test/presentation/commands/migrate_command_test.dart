import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/migrate_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('MigrateCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockMigrationService mockMigration;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockMigration = MockMigrationService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);

      final cmd = MigrateCommand(
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: MockDirectoryService(),
        migrationService: mockMigration,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given MigrationService succeeds, '
        'When bsda migrate runs, '
        'Then completes progress and returns successCode (0)'
        '', () async {
      when(
        () => mockMigration.migrate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
          fresh: any(named: 'fresh'),
          seed: any(named: 'seed'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['migrate']);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete('Database migration finished.'),
      ).called(1);
    });

    test(''
        'Given MigrationService throws an exception, '
        'When bsda migrate runs, '
        'Then fails progress and returns errorSystem (1)'
        '', () async {
      when(
        () => mockMigration.migrate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
          fresh: any(named: 'fresh'),
          seed: any(named: 'seed'),
          force: any(named: 'force'),
        ),
      ).thenThrow(Exception('Connection refused'));

      final exitCode = await runner.run(['migrate']);

      expect(exitCode, equals(1));
      verify(() => mockProgress.fail(any())).called(1);
    });

    test('fresh seed flags are forwarded to MigrationService', () async {
      when(
        () => mockMigration.migrate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
          fresh: any(named: 'fresh'),
          seed: any(named: 'seed'),
          force: any(named: 'force'),
        ),
      ).thenAnswer((_) async {});

      final result = await runner.run(['migrate', '--fresh', '--seed']);

      expect(result, 0);
      verify(
        () => mockMigration.migrate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
          fresh: true,
          seed: true,
          force: false,
        ),
      ).called(1);
      verify(
        () => mockProgress.complete('Database migrations and seeds finished.'),
      ).called(1);
    });

    test('--force without --fresh is rejected as a usage error', () async {
      final result = await runner.run(['migrate', '--force']);

      expect(result, 64);
      verify(() => mockLogger.error(any())).called(1);
      verifyNever(
        () => mockMigration.migrate(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
          fresh: any(named: 'fresh'),
          seed: any(named: 'seed'),
          force: any(named: 'force'),
        ),
      );
    });
  });
}
