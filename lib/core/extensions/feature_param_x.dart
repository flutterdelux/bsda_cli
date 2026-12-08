import 'package:path/path.dart' as p;

import '../../domain/params/feature_param.dart';
import '../../infrastructure/text_modifiers/string_extension.dart';
import 'version_param_x.dart';

extension FeatureParamX on FeatureParam {
  String get featurePath => p.join(versionPath, featureName);
  String get featurePascal => featureName.pascalCase;

  String get repositoryName => '${featureName}_repository';
  String get serviceName => '${featureName}_service';
  String get handlerName => '${featureName}_handler';

  String get repositoryClass => repositoryName.pascalCase;
  String get serviceClass => serviceName.pascalCase;
  String get handlerClass => handlerName.pascalCase;

  String get repositoryObject => repositoryName.camelCase;
  String get serviceObject => serviceName.camelCase;
  String get handlerObject => handlerName.camelCase;

  String get repositoryPath =>
      p.join(featurePath, 'repositories', '$repositoryName.dart');
  String get servicePath =>
      p.join(featurePath, 'services', '$serviceName.dart');
  String get handlerPath =>
      p.join(featurePath, 'handlers', '$handlerName.dart');

  String get modelsPath => p.join(featurePath, 'models');

  String get featureHurlPath => p.join(versionHurlPath, '$featureName.hurl');
}
