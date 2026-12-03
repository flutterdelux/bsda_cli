import 'validation_rule.dart';
import 'validator_regex.dart';

abstract final class FieldValidator {
  /// Validates [payload] against [rules] and returns all validation error messages.
  static List<String> validate({
    required Map<dynamic, dynamic> payload,
    required List<ValidationRule> rules,
  }) {
    final errors = <String>[];

    for (final rule in rules) {
      final field = rule.field;

      if (!payload.containsKey(field)) {
        if (rule.isRequired) {
          errors.add('Missing required field: $field');
        }
        continue;
      }

      final value = payload[field];

      if (value == null) {
        if (!rule.isNullable) {
          errors.add('Field $field cannot be null');
        }
        continue;
      }

      if (!_isValueOfExpectedType(value, rule.type)) {
        errors.add('Field $field must be of type ${rule.type}');
        continue;
      }

      if (value is num) {
        errors.addAll(
          _checkNumberBounds(
            field: field,
            value: value,
            minValue: rule.minValue,
            maxValue: rule.maxValue,
          ),
        );
      } else if (value is String) {
        if (ValidatorRegex.blankRegex.hasMatch(value) || value.isEmpty) {
          errors.add('Field $field cannot be empty');
          continue;
        }

        errors.addAll(
          _checkSingleStringLength(
            field: field,
            value: value,
            minLength: rule.minLength,
            maxLength: rule.maxLength,
          ),
        );

        if (rule.pattern != null && !rule.pattern!.hasMatch(value)) {
          errors.add(
            'Field $field does not match the required pattern format.',
          );
        }
      }
    }

    return errors;
  }
}

// Checks numeric bounds and rejects NaN or non-finite values.
List<String> _checkNumberBounds({
  required String field,
  required num value,
  required num? minValue,
  required num? maxValue,
}) {
  if (value is double && (value.isNaN || !value.isFinite)) {
    return ['Field $field must be a finite number.'];
  }

  final errors = <String>[];
  if (minValue != null && value < minValue) {
    errors.add('Field $field must be greater than or equal to $minValue.');
  }
  if (maxValue != null && value > maxValue) {
    errors.add('Field $field must be less than or equal to $maxValue.');
  }

  return errors;
}

/// Checks whether [value] matches [expectedType] using subtype checks for
/// core types and exact runtimeType comparison as a fallback.
bool _isValueOfExpectedType(dynamic value, Type expectedType) {
  return switch (expectedType) {
    const (num) => value is num,
    const (int) => value is int,
    const (double) => value is double,
    const (String) => value is String,
    const (bool) => value is bool,
    const (List) => value is List,
    const (Map) => value is Map,
    _ => value.runtimeType == expectedType,
  };
}

List<String> _checkSingleStringLength({
  required String field,
  required String value,
  required int? minLength,
  required int? maxLength,
}) {
  final errors = <String>[];

  final length = value.runes.length;

  if (minLength != null && length < minLength) {
    errors.add('Field $field must be at least $minLength characters long.');
  }
  if (maxLength != null && length > maxLength) {
    errors.add('Field $field must not exceed $maxLength characters.');
  }

  return errors;
}
