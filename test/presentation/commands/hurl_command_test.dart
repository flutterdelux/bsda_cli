import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/hurl_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('HurlCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockHurlService mockHurlService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockHurlService = MockHurlService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);

      final cmd = HurlCommand(
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: MockDirectoryService(),
        hurlService: mockHurlService,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given -f without --ver (invalid combination), '
        'When bsda hurl runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final exitCode = await runner.run(['hurl', '-f', 'note']);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
      verifyNever(
        () => mockHurlService.run(
          hurl: any(named: 'hurl'),
          onProgress: any(named: 'onProgress'),
        ),
      );
    });

    test(''
        'Given valid --ver and -f options and HurlService succeeds, '
        'When bsda hurl runs, '
        'Then invokes HurlService.run and returns successCode (0)'
        '', () async {
      when(
        () => mockHurlService.run(
          hurl: any(named: 'hurl'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'hurl',
        '--ver',
        'v1',
        '-f',
        'note',
        '--detail',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockHurlService.run(
          hurl: any(named: 'hurl'),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test(''
        'Given HurlService throws an exception, '
        'When bsda hurl runs, '
        'Then logs error and returns errorSystem (1)'
        '', () async {
      when(
        () => mockHurlService.run(
          hurl: any(named: 'hurl'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(StateError('Hurl not installed'));

      final exitCode = await runner.run(['hurl']);

      expect(exitCode, equals(1));
      verify(() => mockLogger.error(any())).called(1);
    });
  });
}
