import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/gen/gen_sequence_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

void main() {
  setUpAll(registerCommonFallbackValues);

  group('GenSequenceCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockProgress mockProgress;
    late MockDirectoryService mockDir;
    late MockFileService mockFile;
    late MockOperationReportService mockReport;
    late MockSequenceService mockSequenceService;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );
    const modelPath = '/tmp/delux_pos/lib/src/v1/note/models/note.dart';
    const reqPath =
        '/tmp/delux_pos/lib/src/v1/note/models/note_create_request.dart';

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockProgress = MockProgress();
      mockDir = MockDirectoryService();
      mockFile = MockFileService();
      mockReport = MockOperationReportService();
      mockSequenceService = MockSequenceService();

      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(
        () => mockDir.exists('/tmp/delux_pos/lib/src/v1'),
      ).thenAnswer((_) async => true);
      when(
        () => mockDir.exists('/tmp/delux_pos/lib/src/v1/note'),
      ).thenAnswer((_) async => true);
      when(() => mockLogger.progress(any())).thenReturn(mockProgress);
      when(
        () => mockReport.generateReport(
          operationLabel: any(named: 'operationLabel'),
        ),
      ).thenReturn(StringBuffer('Sequence Summary'));

      final cmd = GenSequenceCommand(
        sequenceService: mockSequenceService,
        fileService: mockFile,
        configService: mockConfig,
        logger: mockLogger,
        reportService: mockReport,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given referenced --model file does not exist, '
        'When GenSequenceCommand runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      when(() => mockFile.exists(modelPath)).thenAnswer((_) async => false);

      final exitCode = await runner.run([
        'sequence',
        '--ver',
        'v1',
        '-f',
        'note',
        '--seq',
        'get_note_list',
        '--act',
        'get',
        '--path',
        '/notes',
        '--model',
        'note',
      ]);

      expect(exitCode, equals(64));
      verify(() => mockLogger.error(any())).called(1);
    });

    test(''
        'Given valid sequence options with existing model and req files, '
        'When GenSequenceCommand runs, '
        'Then generates sequence and returns successCode (0)'
        '', () async {
      when(() => mockFile.exists(modelPath)).thenAnswer((_) async => true);
      when(() => mockFile.exists(reqPath)).thenAnswer((_) async => true);
      when(
        () => mockSequenceService.generate(
          sequence: any(named: 'sequence'),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});

      final exitCode = await runner.run([
        'sequence',
        '--ver',
        'v1',
        '-f',
        'note',
        '--seq',
        'create_note',
        '--act',
        'post',
        '--path',
        '/notes',
        '--model',
        'note',
        '--req',
        'note_create_request',
        '--hurl',
      ]);

      expect(exitCode, equals(0));
      verify(
        () => mockProgress.complete(
          'Sequence "create_note" generated successfully!',
        ),
      ).called(1);
    });
  });
}
