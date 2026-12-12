import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_command.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_feature_command.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_migration_command.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_model_command.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_seed_command.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_sequence_command.dart';
import 'package:bsda_cli/presentation/commands/rm/rm_version_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('RmCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockOperationReportService mockReport;
    late MockVersionService mockVersionService;
    late MockFeatureService mockFeatureService;
    late MockModelService mockModelService;
    late MockSequenceService mockSequenceService;
    late MockMigrationService mockMigrationService;
    late MockSeedService mockSeedService;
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
      mockVersionService = MockVersionService();
      mockFeatureService = MockFeatureService();
      mockModelService = MockModelService();
      mockSequenceService = MockSequenceService();
      mockMigrationService = MockMigrationService();
      mockSeedService = MockSeedService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Removal Summary'));

      final rmCmd = RmCommand(
        rmVersionCommand: RmVersionCommand(
          versionService: mockVersionService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        rmFeatureCommand: RmFeatureCommand(
          featureService: mockFeatureService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        rmModelCommand: RmModelCommand(
          modelService: mockModelService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        rmSequenceCommand: RmSequenceCommand(
          sequenceService: mockSequenceService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        rmMigrationCommand: RmMigrationCommand(
          migrationService: mockMigrationService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        rmSeedCommand: RmSeedCommand(
          seedService: mockSeedService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(rmCmd);
    });

    test(''
        'Given invalid or incomplete flag combination, '
        'When bsda rm runs, '
        'Then throws UsageException'
        '', () async {
      expect(() => runner.run(['rm']), throwsA(isA<UsageException>()));
      expect(
        () => runner.run(['rm', '-f', 'note']),
        throwsA(isA<UsageException>()),
      );
    });

    test(''
        'Given --seed initial_roles only, '
        'When bsda rm runs, '
        'Then routes to RmSeedCommand'
        '', () async {
      when(
        () => mockSeedService.remove(
          backend: any(named: 'backend'),
          target: any(named: 'target'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['rm', '--seed', 'initial_roles']);

      expect(exitCode, equals(0));
      verify(
        () => mockSeedService.remove(
          backend: any(named: 'backend'),
          target: 'initial_roles',
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test(''
        'Given --ver v1 only, '
        'When bsda rm runs, '
        'Then routes to RmVersionCommand'
        '', () async {
      when(() => mockDir.exists(any())).thenAnswer((_) async => true);
      when(
        () => mockVersionService.remove(
          version: any(named: 'version'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['rm', '--ver', 'v1']);

      expect(exitCode, equals(0));
      verify(
        () => mockVersionService.remove(
          version: any(named: 'version'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test(''
        'Given -m migrations/2026_init.sql only, '
        'When bsda rm runs, '
        'Then routes to RmMigrationCommand'
        '', () async {
      when(
        () => mockMigrationService.remove(
          backend: any(named: 'backend'),
          target: any(named: 'target'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'rm',
        '-m',
        'migrations/2026_init.sql',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockMigrationService.remove(
          backend: any(named: 'backend'),
          target: 'migrations/2026_init.sql',
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });
  });
}
