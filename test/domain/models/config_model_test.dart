import 'package:bsda_cli/core/constants/cli_info.dart';
import 'package:bsda_cli/domain/models/config_model.dart';
import 'package:test/test.dart';

void main() {
  group('ConfigModel', () {
    test(''
        'Given no dartSdk argument, '
        'When ConfigModel is instantiated, '
        'Then defaults dartSdk to CliInfo.dartSdk'
        '', () {
      const config = ConfigModel(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        cliVersion: '1.0.0',
      );

      expect(config.backendName, equals('delux_pos'));
      expect(config.backendPath, equals('/tmp/delux_pos'));
      expect(config.cliVersion, equals('1.0.0'));
      expect(config.dartSdk, equals(CliInfo.dartSdk));
    });

    test(''
        'Given an explicit dartSdk argument, '
        'When ConfigModel is instantiated, '
        'Then uses the provided dartSdk value'
        '', () {
      const config = ConfigModel(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        cliVersion: '1.0.0',
        dartSdk: '^3.11.0',
      );

      expect(config.dartSdk, equals('^3.11.0'));
    });
  });
}
