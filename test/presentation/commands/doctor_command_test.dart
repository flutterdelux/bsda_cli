import 'package:args/command_runner.dart';
import 'package:bsda_cli/presentation/commands/doctor_command.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../helpers/mocks.dart';

void main() {
  group('DoctorCommand', () {
    late MockDoctorService mockDoctor;
    late MockCliLogger mockLogger;
    late MockDirectoryService mockDir;
    late CommandRunner<int> runner;

    setUp(() {
      mockDoctor = MockDoctorService();
      mockLogger = MockCliLogger();
      mockDir = MockDirectoryService();
      when(() => mockDir.currentPath).thenReturn('/tmp/delux_pos');

      final cmd = DoctorCommand(
        doctorService: mockDoctor,
        logger: mockLogger,
        directoryService: mockDir,
      );
      runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);
    });

    test(''
        'Given all diagnostic checks pass (with optional warning), '
        'When bsda doctor runs, '
        'Then logs results and returns successCode (0)'
        '', () async {
      when(
        () => mockDoctor.runDiagnostics(workingDir: '/tmp/delux_pos'),
      ).thenAnswer(
        (_) async => [
          (title: 'Dart SDK', passed: true, detail: '3.10.0', isWarning: false),
          (
            title: 'Hurl CLI',
            passed: true,
            detail: 'Not installed',
            isWarning: true,
          ),
        ],
      );

      final exitCode = await runner.run(['doctor']);

      expect(exitCode, equals(0));
      verify(() => mockLogger.success('Dart SDK: 3.10.0')).called(1);
      verify(() => mockLogger.warn('Hurl CLI: Not installed')).called(1);
      verify(
        () =>
            mockLogger.success('All critical checks passed! Ready to develop.'),
      ).called(1);
    });

    test(''
        'Given at least one diagnostic check fails, '
        'When bsda doctor runs, '
        'Then logs errors and returns errorSystem (1)'
        '', () async {
      when(
        () => mockDoctor.runDiagnostics(workingDir: '/tmp/delux_pos'),
      ).thenAnswer(
        (_) async => [
          (
            title: 'Docker Runtime (Daemon)',
            passed: false,
            detail: 'Not running',
            isWarning: false,
          ),
        ],
      );

      final exitCode = await runner.run(['doctor']);

      expect(exitCode, equals(1));
      verify(
        () => mockLogger.error('Docker Runtime (Daemon): Not running'),
      ).called(1);
      verify(
        () => mockLogger.error('Doctor found issues that need attention.'),
      ).called(1);
    });
  });
}
