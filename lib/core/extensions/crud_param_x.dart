import 'package:path/path.dart' as p;

import '../../domain/params/crud_param.dart';
import '../../infrastructure/text_modifiers/string_extension.dart';
import 'feature_param_x.dart';

extension CrudParamX on CrudParam {
  String get modelPath => p.join(modelsPath, '$modelName.dart');

  String get modelPascal => modelName.pascalCase;
  String get tableName => featureName;
}
