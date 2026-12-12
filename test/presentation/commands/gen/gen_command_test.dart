import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_command.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_feature_command.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_migration_command.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_model_command.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_seed_command.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_sequence_command.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_version_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('GenCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockFileService mockFile;
    late MockOperationReportService mockReport;
    late MockVersionService mockVersionService;
    late MockFeatureService mockFeatureService;
    late MockMigrationService mockMigrationService;
    late MockSeedService mockSeedService;
    late MockModelService mockModelService;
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
      mockFile = MockFileService();
      mockReport = MockOperationReportService();
      mockVersionService = MockVersionService();
      mockFeatureService = MockFeatureService();
      mockMigrationService = MockMigrationService();
      mockSeedService = MockSeedService();
      mockModelService = MockModelService();
      mockSequenceService = MockSequenceService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Summary'));

      final genCmd = GenCommand(
        genVersionCommand: GenVersionCommand(
          versionService: mockVersionService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        genFeatureCommand: GenFeatureCommand(
          featureService: mockFeatureService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        genMigrationCommand: GenMigrationCommand(
          migrationService: mockMigrationService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        genModelCommand: GenModelCommand(
          modelService: mockModelService,
          fileService: mockFile,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        genSequenceCommand: GenSequenceCommand(
          sequenceService: mockSequenceService,
          fileService: mockFile,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
        genSeedCommand: GenSeedCommand(
          seedService: mockSeedService,
          configService: mockConfig,
          logger: mockLogger,
          reportService: mockReport,
          directoryService: mockDir,
        ),
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(genCmd);
    });

    test(''
        'Given invalid or incomplete flag combination, '
        'When bsda gen runs, '
        'Then throws UsageException'
        '', () async {
      expect(() => runner.run(['gen']), throwsA(isA<UsageException>()));
      expect(
        () => runner.run(['gen', '-f', 'note']),
        throwsA(isA<UsageException>()),
      );
    });

    test(''
        'Given --seed initial_roles only, '
        'When bsda gen runs, '
        'Then routes to GenSeedCommand'
        '', () async {
      when(
        () => mockSeedService.generate(
          seed: any(named: 'seed'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => 'initial_roles.sql');

      final exitCode = await runner.run(['gen', '--seed', 'initial_roles']);

      expect(exitCode, equals(0));
      verify(
        () => mockSeedService.generate(
          seed: any(named: 'seed'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test(''
        'Given --ver v1 only, '
        'When bsda gen runs, '
        'Then routes to GenVersionCommand'
        '', () async {
      when(() => mockDir.exists(any())).thenAnswer((_) async => false);
      when(
        () => mockVersionService.generate(
          version: any(named: 'version'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['gen', '--ver', 'v1']);

      expect(exitCode, equals(0));
      verify(
        () => mockVersionService.generate(
          version: any(named: 'version'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test(''
        'Given -m create_notes_table only, '
        'When bsda gen runs, '
        'Then routes to GenMigrationCommand'
        '', () async {
      when(
        () => mockMigrationService.generate(
          migration: any(named: 'migration'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => '20261210_create_notes_table.sql');

      final exitCode = await runner.run(['gen', '-m', 'create_notes_table']);

      expect(exitCode, equals(0));
      verify(
        () => mockMigrationService.generate(
          migration: any(named: 'migration'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });
  });
}
