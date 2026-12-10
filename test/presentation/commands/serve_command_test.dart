import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/serve_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('ServeCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockServeService mockServeService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockServeService = MockServeService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);

      final cmd = ServeCommand(
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: MockDirectoryService(),
        serveService: mockServeService,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given ServeService succeeds, '
        'When bsda serve runs, '
        'Then invokes ServeService.serve and returns successCode (0)'
        '', () async {
      when(
        () => mockServeService.serve(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run(['serve']);

      expect(exitCode, equals(0));
      verify(
        () => mockServeService.serve(
          backend: workspace,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });

    test(''
        'Given ServeService throws an exception, '
        'When bsda serve runs, '
        'Then logs error and returns errorSystem (1)'
        '', () async {
      when(
        () => mockServeService.serve(
          backend: any(named: 'backend'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenThrow(Exception('Address already in use'));

      final exitCode = await runner.run(['serve']);

      expect(exitCode, equals(1));
      verify(
        () => mockLogger.error(
          'Server stopped with error: Exception: Address already in use',
        ),
      ).called(1);
    });
  });
}
