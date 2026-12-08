import '../../../core/extensions/feature_param_x.dart';
import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/enums/http_action.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/sequence_param.dart';
import '../../text_modifiers/string_extension.dart';

abstract final class ServiceTemplate {
  static String buildSkeleton(FeatureParam feature) {
    return '''
import '../repositories/${feature.repositoryName}.dart';

class ${feature.serviceClass} {
  final ${feature.repositoryClass} _${feature.repositoryObject};

  const ${feature.serviceClass}(this._${feature.repositoryObject});
}
''';
  }

  static String buildMethod(SequenceParam seq) {
    if (seq.isReturnParam) return _buildReturnParam(seq);
    if (seq.isReturn) return _buildReturn(seq);
    if (seq.isParam) return _buildParam(seq);
    return _buildVoid(seq);
  }

  static String _buildReturnParam(SequenceParam seq) {
    final canBeNull = !seq.isList && seq.action != HttpAction.post;
    if (!canBeNull) {
      return '''
  ${seq.returnType} ${seq.methodCamel}(${seq.paramSignature}) async {
    return await _${seq.repositoryObject}.${seq.methodCamel}(${seq.paramArg});
  }
''';
    }

    final varName = seq.modelName!.camelCase;
    return '''
  ${seq.returnType} ${seq.methodCamel}(${seq.paramSignature}) async {
    final $varName = await _${seq.repositoryObject}.${seq.methodCamel}(${seq.paramArg});
    if ($varName == null) throw const NotFoundException(resource: '${seq.modelPascal}');
    return $varName;
  }
''';
  }

  static String _buildReturn(SequenceParam seq) {
    if (seq.isList) {
      return '''
  ${seq.returnType} ${seq.methodCamel}() async {
    return await _${seq.repositoryObject}.${seq.methodCamel}();
  }
''';
    }

    final varName = seq.modelName!.camelCase;
    return '''
  ${seq.returnType} ${seq.methodCamel}() async {
    final $varName = await _${seq.repositoryObject}.${seq.methodCamel}();
    if ($varName == null) throw const NotFoundException(resource: '${seq.modelPascal}');
    return $varName;
  }
''';
  }

  static String _buildParam(SequenceParam seq) {
    if (seq.action == HttpAction.delete) {
      return '''
  Future<bool> ${seq.methodCamel}(${seq.paramSignature}) async {
    final success = await _${seq.repositoryObject}.${seq.methodCamel}(${seq.paramArg});
    if (!success) throw const NotFoundException(resource: '${seq.featurePascal}');
    return success;
  }
''';
    }

    return '''
  Future<void> ${seq.methodCamel}(${seq.paramSignature}) async {
    await _${seq.repositoryObject}.${seq.methodCamel}(${seq.paramArg});
  }
''';
  }

  static String _buildVoid(SequenceParam seq) {
    return '''
  Future<void> ${seq.methodCamel}() async {
    await _${seq.repositoryObject}.${seq.methodCamel}();
  }
''';
  }
}
