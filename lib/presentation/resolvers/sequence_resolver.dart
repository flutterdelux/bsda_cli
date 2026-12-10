import '../../core/constants/rules.dart';
import '../../domain/enums/http_action.dart';
import '../../domain/params/feature_param.dart';
import '../../domain/params/sequence_param.dart';

abstract final class SequenceResolverKeys {
  /// `seq`
  static const seq = 'seq';

  /// `act`
  static const action = 'act';

  /// `path`
  static const path = 'path';

  /// `list`
  static const isList = 'list';

  /// `model`
  static const model = 'model';

  /// `req`
  static const req = 'req';

  /// `hurl`
  static const withHurl = 'hurl';
}

abstract final class SequenceResolver {
  static String? _resolveOptionalModel(dynamic raw, String label) {
    if (raw == null) return null;
    if (raw is! String) {
      throw FormatException('$label must be a String.');
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!Rules.modelRegExp.hasMatch(trimmed)) {
      throw FormatException(
        'Invalid $label format: "$trimmed".\n${Rules.modelDescription}',
      );
    }
    return trimmed;
  }

  static SequenceParam resolve({
    required Map<String, dynamic> data,
    required FeatureParam feature,
    bool isRemoval = false,
  }) {
    // ============ sequence name ============
    final rawSeq = data[SequenceResolverKeys.seq];
    if (rawSeq == null || rawSeq is! String || rawSeq.trim().isEmpty) {
      throw const FormatException('Sequence name is required.');
    }
    final seqName = rawSeq.trim();
    if (!Rules.sequenceRegExp.hasMatch(seqName)) {
      throw FormatException(
        'Invalid sequence name format: "$seqName".\n'
        '${Rules.sequenceDescription}.',
      );
    }

    if (isRemoval) {
      return SequenceParam.fromFeature(
        feature: feature,
        sequenceName: seqName,
        action: HttpAction.delete,
        routePath: '/',
        isList: false,
      );
    }

    // ============ action ============
    final rawAct = data[SequenceResolverKeys.action];
    if (rawAct == null || rawAct is! String || rawAct.trim().isEmpty) {
      throw const FormatException(
        'HTTP action is required (get, post, put, patch, or delete).',
      );
    }
    final action = HttpAction.tryParse(rawAct);
    if (action == null) {
      throw FormatException(
        'Invalid action: "$rawAct". Allowed values: ${HttpAction.values.map((e) => e.value).join(', ')}.',
      );
    }

    // ============ path ============
    final rawPath = data[SequenceResolverKeys.path];
    if (rawPath == null || rawPath is! String || rawPath.trim().isEmpty) {
      throw const FormatException('Route path is required.');
    }
    final trimmedPath = rawPath.trim();
    final routePath = trimmedPath.startsWith('/')
        ? trimmedPath
        : '/$trimmedPath';

    // ============ list ============
    final isList = data[SequenceResolverKeys.isList] == true;

    // ============ hurl ============
    final withHurl = data[SequenceResolverKeys.withHurl] == true;

    // ============ model & request model ============
    final modelName = _resolveOptionalModel(
      data[SequenceResolverKeys.model],
      'Model',
    );
    final reqModelName = _resolveOptionalModel(
      data[SequenceResolverKeys.req],
      'Request model',
    );

    // ============ combination rules ============
    if (isList && modelName == null) {
      throw const FormatException(
        'List response requires a target model to be specified.',
      );
    }

    if (action == HttpAction.get && modelName == null) {
      throw const FormatException(
        'HTTP action "get" requires a return model to be specified.',
      );
    }

    if ((action == HttpAction.post ||
            action == HttpAction.put ||
            action == HttpAction.patch) &&
        reqModelName == null) {
      throw FormatException(
        'HTTP action "${action.value}" requires a request model to be specified.',
      );
    }

    if (action == HttpAction.delete &&
        modelName != null &&
        reqModelName == null) {
      throw const FormatException(
        'HTTP action "delete" with a return model also requires a request model to filter target rows.',
      );
    }

    return SequenceParam.fromFeature(
      feature: feature,
      sequenceName: seqName,
      action: action,
      routePath: routePath,
      isList: isList,
      modelName: modelName,
      reqModelName: reqModelName,
      withHurl: withHurl,
    );
  }
}
