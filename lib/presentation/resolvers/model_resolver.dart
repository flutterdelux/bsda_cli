import '../../core/constants/rules.dart';
import '../../domain/models/prop_model.dart';
import '../../domain/params/feature_param.dart';
import '../../domain/params/model_param.dart';
import 'prop_resolver.dart';

abstract final class ModelResolverKeys {
  /// `model`
  static const model = 'model';

  /// `prop`
  static const prop = 'prop';

  /// `table`
  static const table = 'table';
}

abstract final class ModelResolver {
  static ModelParam resolve({
    required Map<String, dynamic> data,
    required FeatureParam feature,
    bool isRemoval = false,
  }) {
    // ============ model name ============
    final rawName = data[ModelResolverKeys.model];
    if (rawName == null) {
      throw const FormatException('Model name is required.');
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

    if (isRemoval) {
      return ModelParam.fromFeature(
        feature: feature,
        modelName: modelName,
        props: const [],
      );
    }

    // ============ prop ============
    final rawProps = data[ModelResolverKeys.prop];
    if (rawProps == null) {
      throw const FormatException('At least one property is required.');
    }
    if (rawProps is! List || rawProps.isEmpty) {
      throw const FormatException('Model properties must be a non-empty List.');
    }

    final props = <PropModel>[];
    for (final item in rawProps) {
      final mapData = item is String
          ? PropResolver.fromDelimiter(item)
          : item is Map<String, dynamic>
          ? item
          : throw const FormatException(
              'Each property must be a String ("Type:name[:default]") or a Map.',
            );

      props.add(PropResolver.resolve(data: mapData));
    }

    // ============ table ============
    String? tableName;
    final rawTable = data[ModelResolverKeys.table];
    if (rawTable != null) {
      if (rawTable is! String) {
        throw const FormatException('Table name must be String type.');
      }
      final trimmedTable = rawTable.trim();
      if (trimmedTable.isNotEmpty) {
        if (!Rules.tableRegExp.hasMatch(trimmedTable)) {
          throw FormatException(
            'Invalid table name format: "$trimmedTable".\n'
            '${Rules.tableDescription}',
          );
        }
        tableName = trimmedTable;
      }
    }

    return ModelParam.fromFeature(
      feature: feature,
      modelName: modelName,
      props: props,
      tableName: tableName,
    );
  }
}
