import '../../../core/extensions/feature_param_x.dart';
import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/enums/http_action.dart';
import '../../../domain/models/prop_model.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/sequence_param.dart';
import 'handler_helper.dart';

abstract final class HandlerTemplate {
  static String buildSkeleton(FeatureParam feature) {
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

  static String buildRoute(SequenceParam seq) {
    final act = seq.action.value;
    return "    router.$act('${seq.routePath}', ${seq.handlerMethodName});\n";
  }

  static String buildMethodNotAllowedRoute(
    String routePath,
    List<String> supportedMethods,
  ) {
    final methods = supportedMethods.map((m) => "'$m'").join(', ');
    return "    router.all('$routePath', (_) => ResponseHelper.methodNotAllowedExcept([$methods]));";
  }

  static String buildMethod(
    SequenceParam seq, {
    List<PropModel> reqProps = const [],
  }) {
    if (seq.isReturnParam) return _buildReturnParam(seq, reqProps);
    if (seq.isReturn) return _buildReturn(seq);
    if (seq.isParam) return _buildParam(seq, reqProps);
    return _buildVoid(seq);
  }

  static String _buildReturnParam(SequenceParam seq, List<PropModel> reqProps) {
    return '''
  Future<Response> ${seq.handlerMethodName}(Request request) async {
    ${HandlerHelper.buildRequestInput(seq, reqProps)}

    final result = await _${seq.serviceObject}.${seq.methodCamel}(${seq.paramArg});
    ${HandlerHelper.buildModelResponse(seq)}
  }
''';
  }

  static String _buildReturn(SequenceParam seq) {
    return '''
  Future<Response> ${seq.handlerMethodName}(Request request) async {
    final result = await _${seq.serviceObject}.${seq.methodCamel}();
    ${HandlerHelper.buildModelResponse(seq)}
  }
''';
  }

  static String _buildParam(SequenceParam seq, List<PropModel> reqProps) {
    if (seq.action == HttpAction.delete) {
      return '''
  Future<Response> ${seq.handlerMethodName}(Request request) async {
    ${HandlerHelper.buildRequestInput(seq, reqProps)}

    final deleted = await _${seq.serviceObject}.${seq.methodCamel}(${seq.paramArg});
    if (!deleted) {
      return ResponseHelper.notFound(resource: '${seq.featurePascal}');
    }
    return ResponseHelper.deleted(resource: '${seq.featurePascal}');
  }
''';
    }

    return '''
  Future<Response> ${seq.handlerMethodName}(Request request) async {
    ${HandlerHelper.buildRequestInput(seq, reqProps)}

    await _${seq.serviceObject}.${seq.methodCamel}(${seq.paramArg});
    ${HandlerHelper.buildVoidResponse(seq)}
  }
''';
  }

  static String _buildVoid(SequenceParam seq) {
    return '''
  Future<Response> ${seq.handlerMethodName}(Request request) async {
    await _${seq.serviceObject}.${seq.methodCamel}();
    ${HandlerHelper.buildVoidResponse(seq)}
  }
''';
  }
}
