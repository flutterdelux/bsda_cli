import '../../domain/params/feature_param.dart';
import '../text_modifiers/string_extension.dart';

abstract final class FeatureTemplate {
  static String buildRepository(FeatureParam feature) {
    final repoClass = [feature.featureName, 'repository'].join('_').pascalCase;

    return '''
import 'package:postgres/postgres.dart';

class $repoClass {
  final Pool _pool;

  const $repoClass(this._pool);
}
''';
  }

  static String buildService(FeatureParam feature) {
    final fileName = feature.featureName;
    final serviceClass = [fileName, 'service'].join('_').pascalCase;
    final repoName = [fileName, 'repository'].join('_');
    final repoClass = repoName.pascalCase;

    return '''
import '../repositories/$repoName.dart';

class $serviceClass {
  final $repoClass _repository;

  const $serviceClass(this._repository);
}
''';
  }

  static String buildHandler(FeatureParam feature) {
    final fileName = feature.featureName;
    final handlerClass = [fileName, 'handler'].join('_').pascalCase;
    final serviceName = [fileName, 'service'].join('_');
    final serviceClass = serviceName.pascalCase;
    final serviceVar = serviceName.camelCase;

    return '''
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/$serviceName.dart';

class $handlerClass {
  final $serviceClass _$serviceVar;

  const $handlerClass(this._$serviceVar);

  Router get router {
    final router = Router();

    return router;
  }
}
''';
  }
}
