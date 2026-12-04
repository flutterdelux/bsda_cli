import '../../core/constants/rules.dart';
import '../../domain/params/crud_param.dart';
import '../../domain/params/feature_param.dart';
import 'model_resolver.dart';

abstract final class CrudResolverKeys {
  static const crud = 'crud';
  static const model = ModelResolverKeys.model;
}

abstract final class CrudResolver {
  static CrudParam resolve({
    required Map<String, dynamic> data,
    required FeatureParam feature,
  }) {
    final rawName = data[CrudResolverKeys.model];
    if (rawName == null) {
      throw const FormatException('Model name is required (e.g., note).');
    }
    if (rawName is! String) {
      throw const FormatException('Model name must be String type.');
    }

    final modelName = rawName.trim();
    if (!Rules.modelRegExp.hasMatch(modelName)) {
      throw FormatException(
        'Invalid model name format: "$modelName".\n'
        '${Rules.modelDescription}',
      );
    }

    return CrudParam.fromFeature(feature: feature, modelName: modelName);
  }
}
