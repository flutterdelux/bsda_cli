import 'package:bsda_cli/core/constants/cli_info.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/infrastructure/templates/config_template.dart';
import 'package:test/test.dart';

void main() {
  group('ConfigTemplate', () {
    const backend = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    test(''
        'Given a backendName, '
        'When buildConfig is called, '
        'Then generates YAML containing name, cli version, and dartSdk'
        '', () {
      final result = ConfigTemplate.buildConfig(backendName: 'delux_pos');

      expect(result, contains('name: delux_pos'));
      expect(result, contains('bsda_cli: "${CliInfo.version}"'));
      expect(result, contains('dart_sdk: ${CliInfo.dartSdk}'));
    });

    test(''
        'Given a BackendParam, '
        'When buildRun is called, '
        'Then generates minimal executable bash script header'
        '', () {
      final result = ConfigTemplate.buildRun(backend);

      expect(result, equals('#!/bin/bash\nset -e\n'));
    });

    test(''
        'Given a BackendParam, '
        'When buildRunExample is called, '
        'Then generates full CRUD scaffolding commands with create_note first'
        '', () {
      final result = ConfigTemplate.buildRunExample(backend);

      expect(result, contains('bsda gen \\\n    --ver v1'));
      expect(result, contains('--table notes'));
      expect(
        result.indexOf('--seq create_note'),
        lessThan(result.indexOf('--seq get_note_list')),
      );
      expect(result, contains('bsda drb'));
      expect(result, contains('bsda fix-import'));
    });
  });
}
