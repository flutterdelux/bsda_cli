import 'package:args/command_runner.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/presentation/commands/wrapper/feature_gate_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../../helpers/mocks.dart';

class _DummyFeatureGateCommand extends FeatureGateCommand {
  @override
  final bool featureShouldExists;
  FeatureParam? resolvedFeature;

  _DummyFeatureGateCommand({
    required this.featureShouldExists,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  });

  @override
  String get name => 'fgate';

  @override
  String get description => 'Feature gate test command';

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    resolvedFeature = feature;
    return successCode;
  }
}

void main() {
  group('FeatureGateCommand', () {
    late MockConfigService mockConfig;
    late MockCliLogger mockLogger;
    late MockDirectoryService mockDir;

    const workspace = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );
    const versionDir = '/tmp/delux_pos/lib/src/v1';
    const featureDir = '/tmp/delux_pos/lib/src/v1/note';

    setUp(() {
      mockConfig = MockConfigService();
      mockLogger = MockCliLogger();
      mockDir = MockDirectoryService();
      when(() => mockConfig.bsdaWorkspace).thenAnswer((_) async => workspace);
      when(() => mockDir.exists(versionDir)).thenAnswer((_) async => true);
    });

    CommandRunner<int> buildRunner(_DummyFeatureGateCommand cmd) =>
        CommandRunner<int>('bsda', 'test')..addCommand(cmd);

    test(''
        'Given featureShouldExists is true and feature directory is missing, '
        'When command runs, '
        'Then returns errorUsage (64)'
        '', () async {
      when(() => mockDir.exists(featureDir)).thenAnswer((_) async => false);
      final cmd = _DummyFeatureGateCommand(
        featureShouldExists: true,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: mockDir,
      );

      final exitCode = await buildRunner(
        cmd,
      ).run(['fgate', '--ver', 'v1', '-f', 'note']);

      expect(exitCode, equals(64));
      expect(cmd.resolvedFeature, isNull);
    });

    test(''
        'Given featureShouldExists is false and feature directory does not exist yet, '
        'When command runs, '
        'Then passes resolved FeatureParam to handleFeatureGate'
        '', () async {
      when(() => mockDir.exists(featureDir)).thenAnswer((_) async => false);
      final cmd = _DummyFeatureGateCommand(
        featureShouldExists: false,
        configService: mockConfig,
        logger: mockLogger,
        reportService: MockOperationReportService(),
        directoryService: mockDir,
      );

      final exitCode = await buildRunner(
        cmd,
      ).run(['fgate', '--ver', 'v1', '-f', 'note']);

      expect(exitCode, equals(0));
      expect(cmd.resolvedFeature?.featureName, equals('note'));
    });
  });
}
