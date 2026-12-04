import '../../core/extensions/feature_param_x.dart';
import '../../domain/params/feature_param.dart';

abstract final class FeatureTemplate {
  static String buildRepository(FeatureParam feature) {
    return '''
import '../../../shared/utils/database_service.dart';

class ${feature.repositoryClass} {
  final DatabaseService _dbService;

  const ${feature.repositoryClass}(this._dbService);
}
''';
  }

  static String buildService(FeatureParam feature) {
    return '''
import '../repositories/${feature.repositoryName}.dart';

class ${feature.serviceClass} {
  final ${feature.repositoryClass} _${feature.repositoryObject};

  const ${feature.serviceClass}(this._${feature.repositoryObject});
}
''';
  }

  static String buildHandler(FeatureParam feature) {
    return '''
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/${feature.serviceName}.dart';

class ${feature.handlerClass} {
  final ${feature.serviceClass} _${feature.serviceObject};

  const ${feature.handlerClass}(this._${feature.serviceObject});

  Router get router {
    final router = Router();

    return router;
  }
}
''';
  }
}
