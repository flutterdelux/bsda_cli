import '../../core/extensions/crud_param_x.dart';
import '../../core/extensions/feature_param_x.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/crud_param.dart';
import '../text_modifiers/string_extension.dart';
import 'prop_helper_template.dart';

abstract final class HandlerMethodTemplate {
  static String buildRoutes(CrudParam crud, List<PropModel> props) {
    final routePath = crud.featureName;
    final modelPascal = crud.modelPascal;
    final keyCamel = props.first.name.camelCase;

    return '''
    router.get('/$routePath', _get${modelPascal}List);
    router.get('/$routePath/<$keyCamel>', _get${modelPascal}Detail);
    router.post('/$routePath', _create$modelPascal);
    router.put('/$routePath/<$keyCamel>', _update$modelPascal);
    router.delete('/$routePath/<$keyCamel>', _delete$modelPascal);
''';
  }

  static String buildMethods(CrudParam crud, List<PropModel> props) {
    final serviceObj = crud.serviceObject;
    final modelPascal = crud.modelPascal;
    final modelCamel = crud.modelName.camelCase;
    final identifier = props.first;
    final keyCamel = identifier.name.camelCase;
    final keySnake = identifier.name.snakeCase;
    final isIntKey = identifier.type == 'int';

    const ignoreInputProps = ['created_at', 'updated_at'];

    final inputProps = props.where((p) {
      if (ignoreInputProps.contains(p.name)) return false;
      if (p.name == keySnake &&
          (isIntKey || PropHelperTemplate.isUuidIdentifier(p))) {
        return false;
      }
      return true;
    }).toList();

    final allowedKeys = inputProps
        .map((p) => "'${p.name.snakeCase}'")
        .join(', ');

    final createRules = inputProps
        .map((p) {
          final baseType = p.type.replaceAll('?', '');
          final isNullable = p.type.endsWith('?');
          final isRequired = !isNullable && p.defaultValue.isEmpty;
          return "ValidationRule(field: '${p.name.snakeCase}', type: $baseType, isRequired: $isRequired, isNullable: $isNullable),";
        })
        .join('\n      ');

    final updateRules = inputProps
        .map((p) {
          final baseType = p.type.replaceAll('?', '');
          final isNullable = p.type.endsWith('?');
          return "ValidationRule(field: '${p.name.snakeCase}', type: $baseType, isRequired: false, isNullable: $isNullable),";
        })
        .join('\n      ');

    final parseKeySnippet = isIntKey
        ? '''
    final $keyCamel = int.tryParse(request.params['$keyCamel'] ?? '');
    if ($keyCamel == null) {
      return ResponseHelper.badRequest(['Invalid $keyCamel parameter']);
    }'''
        : '''
    final $keyCamel = request.params['$keyCamel'];
    if ($keyCamel == null || $keyCamel.isEmpty) {
      return ResponseHelper.badRequest(['Missing $keyCamel parameter']);
    }''';

    return '''

  // ==================== $modelPascal Endpoints ====================

  Future<Response> _get${modelPascal}List(Request request) async {
    final items = await _$serviceObj.get${modelPascal}List();
    return ResponseHelper.fetched(
      resource: '$modelPascal',
      data: items.map((e) => e.toJson()).toList(),
    );
  }

  Future<Response> _get${modelPascal}Detail(Request request) async {
$parseKeySnippet

    final item = await _$serviceObj.get${modelPascal}Detail($keyCamel);
    if (item == null) {
      return ResponseHelper.notFound(resource: '$modelPascal');
    }

    return ResponseHelper.found(
      resource: '$modelPascal',
      data: item.toJson(),
    );
  }

  Future<Response> _create$modelPascal(Request request) async {
    final parsed = RequestValidator.parseBody(await request.readAsString());
    if (parsed.error != null || parsed.payload == null) {
      return ResponseHelper.malformedJson([parsed.error!]);
    }

    final payload = parsed.payload!;
    final errors = [
      ...RequestValidator.checkAllowedKeys(
        payload: payload,
        allowedKeys: const {$allowedKeys},
      ),
      ...FieldValidator.validate(
        payload: payload,
        rules: const [
          $createRules
        ],
      ),
    ];

    if (errors.isNotEmpty) {
      return ResponseHelper.validationError(errors);
    }

    final $modelCamel = $modelPascal.fromJson({
      ...payload,
      ${isIntKey
        ? "'$keySnake': 0,"
        : PropHelperTemplate.isUuidIdentifier(identifier)
        ? "'$keySnake': '',"
        : ''}
      ${props.any((p) => p.name == 'created_at') ? "'created_at': DateTime.now().toUtc().toIso8601String()," : ''}
      ${props.any((p) => p.name == 'updated_at') ? "'updated_at': DateTime.now().toUtc().toIso8601String()," : ''}
    });

    final created = await _$serviceObj.create$modelPascal($modelCamel);

    return ResponseHelper.created(
      resource: '$modelPascal',
      data: created.toJson(),
    );
  }

  Future<Response> _update$modelPascal(Request request) async {
$parseKeySnippet

    final parsed = RequestValidator.parseBody(await request.readAsString());
    if (parsed.error != null || parsed.payload == null) {
      return ResponseHelper.malformedJson([parsed.error!]);
    }

    final payload = parsed.payload!;
    final errors = [
      ...RequestValidator.checkAllowedKeys(
        payload: payload,
        allowedKeys: const {$allowedKeys},
      ),
      ...FieldValidator.validate(
        payload: payload,
        rules: const [
          $updateRules
        ],
      ),
    ];

    if (errors.isNotEmpty) {
      return ResponseHelper.validationError(errors);
    }

    final existing = await _$serviceObj.get${modelPascal}Detail($keyCamel);
    if (existing == null) {
      return ResponseHelper.notFound(resource: '$modelPascal');
    }

    final $modelCamel = $modelPascal.fromJson({
      ...existing.toJson(),
      ...payload,
      '$keySnake': $keyCamel,
    });

    final updated = await _$serviceObj.update$modelPascal($modelCamel);
    if (updated == null) {
      return ResponseHelper.notFound(resource: '$modelPascal');
    }

    return ResponseHelper.updated(
      resource: '$modelPascal',
      data: updated.toJson(),
    );
  }

  Future<Response> _delete$modelPascal(Request request) async {
$parseKeySnippet

    final success = await _$serviceObj.delete$modelPascal($keyCamel);
    if (!success) {
      return ResponseHelper.notFound(resource: '$modelPascal');
    }

    return ResponseHelper.deleted(resource: '$modelPascal');
  }
''';
  }
}
