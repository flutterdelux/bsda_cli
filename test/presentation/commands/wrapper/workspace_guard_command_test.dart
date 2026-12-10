import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/infrastructure/services/helpers/config_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/presentation/cli_logger.dart';
import 'package:bsda_cli/presentation/commands/wrapper/workspace_guard_command.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:test/test.dart';

class _QuietLogger extends Logger {
  final List<String?> errors = [];
  @override
  void info(String? message, {LogStyle? style}) {}
  @override
  void err(String? message, {LogStyle? style}) => errors.add(message);
}

class _StubConfigService extends ConfigService {
  final BackendParam? workspace;

  _StubConfigService(this.workspace)
    : super(directoryService: DirectoryService(), fileService: FileService());

  @override
  Future<BackendParam?> get bsdaWorkspace async => workspace;
}

class _DummyWorkspaceCommand extends WorkspaceGuardCommand {
  BackendParam? receivedBackend;

  _DummyWorkspaceCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  });

  @override
  String get name => 'guarded';

  @override
  String get description => 'Guarded test command';

  @override
  Future<int> handle(BackendParam backend) async {
    receivedBackend = backend;
    return successCode;
  }
}

void main() {
  group('WorkspaceGuardCommand', () {
    test(''
        'Given bsdaWorkspace returns null (outside BSDA project), '
        'When command runs, '
        'Then logs error and returns errorUsage (64)'
        '', () async {
      final spyLog = _QuietLogger();
      final cmd = _DummyWorkspaceCommand(
        configService: _StubConfigService(null),
        logger: CliLogger(logger: spyLog),
        reportService: OperationReportService(
          directoryService: DirectoryService(),
        ),
        directoryService: DirectoryService(),
      );
      final runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);

      final exitCode = await runner.run(['guarded']);

      expect(exitCode, equals(64));
      expect(cmd.receivedBackend, isNull);
      expect(spyLog.errors.first, contains('BSDA workspace root'));
    });

    test(''
        'Given bsdaWorkspace returns a valid BackendParam, '
        'When command runs, '
        'Then delegates to handle(backend) and returns successCode (0)'
        '', () async {
      const workspace = BackendParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );
      final cmd = _DummyWorkspaceCommand(
        configService: _StubConfigService(workspace),
        logger: CliLogger(logger: _QuietLogger()),
        reportService: OperationReportService(
          directoryService: DirectoryService(),
        ),
        directoryService: DirectoryService(),
      );
      final runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);

      final exitCode = await runner.run(['guarded']);

      expect(exitCode, equals(0));
      expect(cmd.receivedBackend, equals(workspace));
    });
  });
}
