import 'dart:convert';

import '../../core/extensions/sequence_param_x.dart';
import '../../domain/enums/http_action.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/sequence_param.dart';

abstract final class HurlTemplate {
  static String buildBlock(
    SequenceParam seq, {
    List<PropModel> reqProps = const [],
  }) {
    final method = seq.action.value.toUpperCase();
    final resolvedPath = _resolveHurlPath(seq);
    final url = '{{host}}/api/${seq.versionName}$resolvedPath';

    final pathKeys = seq.pathParams.toSet();
    final bodyProps = reqProps
        .where((p) => !pathKeys.contains(p.name))
        .toList();

    final buffer = StringBuffer()
      ..writeln('# @seq: ${seq.sequenceName}')
      ..writeln('$method $url');

    if (bodyProps.isNotEmpty) {
      buffer.writeln('Content-Type: application/json');
      final sampleMap = <String, dynamic>{
        for (final prop in bodyProps) prop.name: _sampleValue(prop),
      };
      const encoder = JsonEncoder.withIndent('  ');
      buffer.writeln(encoder.convert(sampleMap));
    }

    final expectedStatus = _expectedStatusCode(seq);
    buffer.writeln('HTTP $expectedStatus');

    if (seq.action == HttpAction.post && seq.hasModel) {
      buffer
        ..writeln('[Captures]')
        ..writeln('${seq.featureName}_id: jsonpath "\$.data.id"');
    }

    return buffer.toString().trimRight();
  }

  static String _resolveHurlPath(SequenceParam seq) {
    return seq.routePath.replaceAllMapped(RegExp(r'<([^>]+)>'), (match) {
      final param = match.group(1)!;
      if (param == 'id') return '{{${seq.featureName}_id}}';
      return '1';
    });
  }

  static int _expectedStatusCode(SequenceParam seq) {
    if (seq.action == HttpAction.post) return 201;
    if (seq.action == HttpAction.delete && !seq.hasModel) return 204;
    return 200;
  }

  static dynamic _sampleValue(PropModel prop) {
    final baseType = prop.type.replaceAll('?', '');
    return switch (baseType) {
      'int' => 1,
      'double' => 10.0,
      'bool' => true,
      'DateTime' => '2026-01-01T00:00:00Z',
      _ => 'sample_${prop.name}',
    };
  }
}
