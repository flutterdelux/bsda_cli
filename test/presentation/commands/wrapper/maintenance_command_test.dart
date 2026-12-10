import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/presentation/commands/wrapper/maintenance_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

class _DummyMaintenanceCommand extends MaintenanceCommand {
  bool executed = false;

  _DummyMaintenanceCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  });

  @override
  String get name => 'maint';

  @override
  String get description => 'Maintenance test command';

  @override
  Future<int> handleMaintenance(BackendParam backend) async {
    executed = true;
    return successCode;
  }
}

void main() {
  group('MaintenanceCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late _DummyMaintenanceCommand cmd;
    late CommandRunner<int> runner;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);

      cmd = _DummyMaintenanceCommand(
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: MockDirectoryService(),
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given unexpected positional rest arguments, '
        'When command runs, '
        'Then rejects with errorUsage (64) without calling handleMaintenance'
        '', () async {
      final exitCode = await runner.run(['maint', 'unexpected_arg']);

      expect(exitCode, equals(64));
      expect(cmd.executed, isFalse);
      verify(() => mockLogger.error('Invalid command.')).called(1);
    });

    test(''
        'Given no extra positional arguments inside workspace, '
        'When command runs, '
        'Then calls handleMaintenance and returns 0'
        '', () async {
      final exitCode = await runner.run(['maint']);

      expect(exitCode, equals(0));
      expect(cmd.executed, isTrue);
    });
  });
}
