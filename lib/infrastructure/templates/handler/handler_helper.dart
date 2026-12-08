import '../../../core/extensions/feature_param_x.dart';
import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/enums/http_action.dart';
import '../../../domain/models/prop_model.dart';
import '../../../domain/params/sequence_param.dart';
import '../../text_modifiers/string_extension.dart';

abstract final class HandlerHelper {
  static String buildRequestInput(SequenceParam seq, List<PropModel> reqProps) {
    final pathKeys = seq.pathParams;
    final bodyProps = reqProps
        .where((p) => !pathKeys.contains(p.name))
        .toList();

    final segments = <String>[];

    // 1. Parse path parameters jika ada di route (misal /notes/<id>)
    for (final rawKey in pathKeys) {
      final keyCamel = rawKey.camelCase;
      final matchedProp = reqProps.where((p) => p.name == rawKey).firstOrNull;
      final isInt = matchedProp?.type == 'int';

      if (isInt) {
        segments.add('''
    final $keyCamel = int.tryParse(request.params['$keyCamel'] ?? '');
    if ($keyCamel == null) {
      return ResponseHelper.badRequest(['Invalid $keyCamel parameter']);
    }''');
      } else {
        segments.add('''
    final $keyCamel = request.params['$keyCamel'];
    if ($keyCamel == null || $keyCamel.isEmpty) {
      return ResponseHelper.badRequest(['Missing $keyCamel parameter']);
    }''');
      }
    }

    // 2. Jika hanya ada path params (tidak ada body props), langsung bentuk ReqModel
    if (bodyProps.isEmpty) {
      final pathEntries = pathKeys
          .map((k) => "'$k': ${k.camelCase},")
          .join('\n      ');
      segments.add('''
    final ${seq.reqCamel} = ${seq.reqPascal}.fromJson({
      $pathEntries
    });''');
      return segments.join('\n\n').trim();
    }

    // 3. Validasi JSON body jika ada body fields
    final allowedKeys = bodyProps.map((p) => "'${p.name}'").join(', ');
    final isPartialAction = seq.action == HttpAction.patch;

    final rules = bodyProps
        .map((p) {
          final baseType = p.type.replaceAll('?', '');
          final isNullable = p.type.endsWith('?');
          final isRequired =
              !isPartialAction && !isNullable && p.defaultValue.isEmpty;
          return "ValidationRule(field: '${p.name}', type: $baseType, isRequired: $isRequired, isNullable: $isNullable),";
        })
        .join('\n          ');

    final pathMergeEntries = pathKeys.isEmpty
        ? ''
        : '\n      ${pathKeys.map((k) => "'$k': ${k.camelCase},").join('\n      ')}';

    segments.add('''
    final parsed = RequestValidator.parseBody(await request.readAsString());
    if (parsed.error != null) {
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
          $rules
        ],
      ),
    ];

    if (errors.isNotEmpty) {
      return ResponseHelper.validationError(errors);
    }

    final ${seq.reqCamel} = ${seq.reqPascal}.fromJson({
      ...payload,$pathMergeEntries
    });''');

    return segments.join('\n\n').trim();
  }

  static String buildModelResponse(SequenceParam seq) {
    final resourceName = seq.modelPascal!;

    if (seq.isList) {
      return '''
    return ResponseHelper.fetched(
      resource: '$resourceName',
      data: result.map((e) => e.toJson()).toList(),
    );'''
          .trim();
    }

    return switch (seq.action) {
      HttpAction.post =>
        '''
    return ResponseHelper.created(
      resource: '$resourceName',
      data: result.toJson(),
    );'''
            .trim(),
      HttpAction.put || HttpAction.patch =>
        '''
    return ResponseHelper.updated(
      resource: '$resourceName',
      data: result.toJson(),
    );'''
            .trim(),
      _ =>
        '''
    return ResponseHelper.found(
      resource: '$resourceName',
      data: result.toJson(),
    );'''
            .trim(),
    };
  }

  static String buildVoidResponse(SequenceParam seq) {
    final resourceName = seq.featurePascal;

    return switch (seq.action) {
      HttpAction.post =>
        "return ResponseHelper.created(resource: '$resourceName');",
      HttpAction.put || HttpAction.patch =>
        "return ResponseHelper.updated(resource: '$resourceName');",
      HttpAction.delete =>
        "return ResponseHelper.deleted(resource: '$resourceName');",
      HttpAction.get =>
        "return ResponseHelper.fetched(resource: '$resourceName');",
    };
  }
}
