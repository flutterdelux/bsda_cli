import 'package:path/path.dart' as p;

import '../../domain/params/version_param.dart';

extension VersionParamX on VersionParam {
  String get versionPath => p.join(backendPath, 'lib', 'src', versionName);
  String get injectionPath =>
      p.join(versionPath, '${versionName}_injection.dart');
  String get routerPath => p.join(versionPath, '${versionName}_router.dart');
  String get barrelPath => p.join(versionPath, '$versionName.dart');
}
