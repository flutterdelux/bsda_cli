import 'package:bsda_cli/core/extensions/backend_param_x.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:test/test.dart';

void main() {
  group('BackendParamX', () {
    const backend = BackendParam(
      backendName: 'delux_pos',
      backendPath: '/tmp/delux_pos',
    );

    test(''
        'Given a BackendParam, '
        'When workspace and entry point getters are accessed, '
        'Then resolves expected paths'
        '', () {
      expect(backend.configPath, equals('/tmp/delux_pos/.bsda/config.yaml'));
      expect(backend.relativeConfigPath, equals('.bsda/config.yaml'));
      expect(backend.runPath, equals('/tmp/delux_pos/.bsda/run.sh'));
      expect(backend.relativeRunPath, equals('.bsda/run.sh'));
      expect(backend.migratePath, equals('/tmp/delux_pos/bin/migrate.dart'));
      expect(
        backend.rmMigratePath,
        equals('/tmp/delux_pos/bin/rm_migrate.dart'),
      );
      expect(backend.seedPath, equals('/tmp/delux_pos/bin/seed.dart'));
      expect(backend.rmSeedPath, equals('/tmp/delux_pos/bin/rm_seed.dart'));
      expect(backend.serverPath, equals('/tmp/delux_pos/bin/server.dart'));
      expect(backend.hurlPath, equals('/tmp/delux_pos/test/hurl'));
    });

    test(''
        'Given a BackendParam, '
        'When shared module and helper paths are accessed, '
        'Then resolves expected lib/src/shared paths'
        '', () {
      expect(backend.sharedPath, equals('/tmp/delux_pos/lib/src/shared'));
      expect(
        backend.databaseClientPath,
        equals('/tmp/delux_pos/lib/src/shared/databases/database_client.dart'),
      );
      expect(
        backend.responseHelperPath,
        equals('/tmp/delux_pos/lib/src/shared/utils/response_helper.dart'),
      );
      expect(
        backend.fieldValidatorPath,
        equals('/tmp/delux_pos/lib/src/shared/validators/field_validator.dart'),
      );
      expect(
        backend.appExceptionPath,
        equals('/tmp/delux_pos/lib/src/shared/errors/app_exception.dart'),
      );
    });
  });
}
