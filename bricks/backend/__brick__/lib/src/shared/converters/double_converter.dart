import 'package:json_annotation/json_annotation.dart';

class DoubleConverter extends JsonConverter<double, Object> {
  const DoubleConverter();

  @override
  double fromJson(Object json) {
    if (json is num) return json.toDouble();
    return double.parse(json.toString());
  }

  @override
  double toJson(double object) {
    return object;
  }
}

class NullableDoubleConverter extends JsonConverter<double?, Object?> {
  const NullableDoubleConverter();

  @override
  double? fromJson(Object? json) {
    if (json == null) return null;
    if (json is num) return json.toDouble();
    return double.parse(json.toString());
  }

  @override
  double? toJson(double? object) {
    return object;
  }
}
