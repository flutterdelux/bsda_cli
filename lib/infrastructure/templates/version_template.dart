import '../../domain/params/version_param.dart';

abstract final class VersionTemplate {
  static String buildRouter(VersionParam version) {
    final className = '${version.versionName.toUpperCase()}Router';
    return '''
import 'package:shelf_router/shelf_router.dart';

import '../shared/di/injection.dart';

class $className {
  Router get router {
    final router = Router();

    return router;
  }
}
''';
  }

  static String buildInjection(VersionParam version) {
    final vUpper = version.versionName.toUpperCase();
    return '''
import '../shared/di/injection.dart';
import '../shared/utils/database_service.dart';

void register${vUpper}Dependencies() {
  final db = sl<DatabaseService>();
}
''';
  }

  static String buildBarrel(VersionParam version) {
    return '''
export '${version.versionName}_injection.dart';
export '${version.versionName}_router.dart';
''';
  }
}
