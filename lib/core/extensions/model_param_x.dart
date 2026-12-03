import 'package:path/path.dart' as p;

import '../../domain/params/model_param.dart';
import 'feature_param_x.dart';

extension ModelParamX on ModelParam {
  String get modelPath => p.join(modelsPath, '$modelName.dart');
}
