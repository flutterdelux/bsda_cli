import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/seed_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('SeedCommand', () {
    late MockConfigService config;
    late MockCliLogger logger;
    late MockProgress progress;
    late MockSeedService seedService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'notes_api',
      backendPath: '/tmp/notes_api',
    );

    setUp(() {
      config = MockConfigService();
      logger = MockCliLogger();
      progress = MockProgress();
      seedService = MockSeedService();
      when(() => config.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => logger.progress(any())).thenReturn(progress);
      runner = CommandRunner<int>('bsda', 'test')
        ..addCommand(
          SeedCommand(
            seedService: seedService,
            configService: config,
            logger: logger,
            reportService: MockOperationReportService(),
            directoryService: MockDirectoryService(),
          ),
        );
    });

    test('runs pending seeds and completes successfully', () async {
      when(
        () => seedService.seed(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final result = await runner.run(['seed']);

      expect(result, 0);
      verify(() => progress.complete('Database seeding finished.')).called(1);
    });

    test('returns system error when seeding fails', () async {
      when(
        () => seedService.seed(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(StateError('database unavailable'));

      final result = await runner.run(['seed']);

      expect(result, 1);
      verify(() => progress.fail(any())).called(1);
    });
  });
}
