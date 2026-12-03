import 'package:path/path.dart' as p;

import '../../domain/params/migration_param.dart';

extension MigrationParamX on MigrationParam {
  String get migrationsDir => p.join(backendPath, 'migrations');
}
