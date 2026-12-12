import 'package:path/path.dart' as p;

import '../../domain/params/sequence_param.dart';
import '../../infrastructure/text_modifiers/string_extension.dart';
import 'backend_param_x.dart';
import 'feature_param_x.dart';

extension SequenceParamX on SequenceParam {
  String get methodCamel => sequenceName.camelCase;
  String get handlerMethodName => '_$methodCamel';

  bool get hasModel => modelName != null;
  bool get hasReq => reqModelName != null;

  bool get isReturnParam => hasModel && hasReq;
  bool get isReturn => hasModel && !hasReq;
  bool get isParam => !hasModel && hasReq;
  bool get isVoid => !hasModel && !hasReq;

  String? get modelPascal => modelName?.pascalCase;
  String? get reqPascal => reqModelName?.pascalCase;
  String? get reqCamel => reqModelName?.camelCase;

  String? get featureModelPath =>
      modelName == null ? null : p.join(modelsPath, '$modelName.dart');
  String? get sharedModelPath =>
      modelName == null ? null : p.join(sharedModelsPath, '$modelName.dart');

  /// Request models are feature-specific; they do not fall back to shared.
  String? get reqModelPath =>
      reqModelName == null ? null : p.join(modelsPath, '$reqModelName.dart');

  String get returnType {
    if (!hasModel) return 'Future<void>';
    final inner = isList ? 'List<$modelPascal>' : '$modelPascal';
    return 'Future<$inner>';
  }

  String get paramSignature => hasReq ? '$reqPascal $reqCamel' : '';
  String get paramArg => hasReq ? '$reqCamel' : '';

  List<String> get pathParams {
    final matches = RegExp(r'<([a-zA-Z0-9_]+)>').allMatches(routePath);
    return matches.map((m) => m.group(1)!).toList();
  }
}
