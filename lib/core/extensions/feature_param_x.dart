import 'package:path/path.dart' as p;

import '../../domain/params/feature_param.dart';
import 'version_param_x.dart';

extension FeatureParamX on FeatureParam {
  String get featurePath => p.join(versionPath, featureName);
  String get handlerPath =>
      p.join(featurePath, 'handlers', '${featureName}_handler.dart');
  String get servicePath =>
      p.join(featurePath, 'services', '${featureName}_service.dart');
  String get repositoryPath =>
      p.join(featurePath, 'repositories', '${featureName}_repository.dart');
  String get modelsPath => p.join(featurePath, 'models');
}
