import 'package:args/command_runner.dart';
import 'package:bsda_cli/presentation/commands/wrapper/base_command.dart';
import 'package:test/test.dart';

class _DummyBaseCommand extends BaseCommand {
  bool? detectedMigration;
  bool? detectedListFlag;

  _DummyBaseCommand() {
    argParser
      ..addOption('migration', abbr: 'm')
      ..addFlag('list', abbr: 'l');
  }

  @override
  String get name => 'dummy';

  @override
  String get description => 'Dummy command for testing BaseCommand';

  @override
  Future<int> run() async {
    detectedMigration = hasOption('migration', abbr: 'm');
    detectedListFlag = hasFlag('list', abbr: 'l');
    return successCode;
  }
}

void main() {
  group('BaseCommand', () {
    test(''
        'Given short option abbreviation -m and omitted flag -l, '
        'When hasOption and hasFlag are called, '
        'Then detects provided option and omitted flag accurately'
        '', () async {
      final cmd = _DummyBaseCommand();
      final runner = CommandRunner<int>('bsda', 'test')..addCommand(cmd);

      final exitCode = await runner.run(['dummy', '-m', 'init.sql']);

      expect(exitCode, equals(0));
      expect(cmd.detectedMigration, isTrue);
      expect(cmd.detectedListFlag, isFalse);
    });
  });
}
