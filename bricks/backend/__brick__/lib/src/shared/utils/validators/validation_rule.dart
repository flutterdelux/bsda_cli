import 'package:freezed_annotation/freezed_annotation.dart';

part 'validation_rule.freezed.dart';

@freezed
abstract class ValidationRule with _$ValidationRule {
  const factory ValidationRule({
    required String field,
    required Type type,
    @Default(true) bool isRequired,
    @Default(false) bool isNullable,
    int? minLength,
    int? maxLength,
    RegExp? pattern,
    num? minValue,
    num? maxValue,
  }) = _ValidationRule;
}
