import 'package:path/path.dart' as p;

import '../../domain/params/seed_param.dart';

extension SeedParamX on SeedParam {
  String get seedsDir => p.join(backendPath, 'seeds');
  String get seedFileName => '$seedName.sql';
  String get seedPath => p.join(seedsDir, seedFileName);
}
