import 'package:json_annotation/json_annotation.dart';

import '../enums/user_role.dart';

class UserRoleConverter extends JsonConverter<UserRole, String> {
  const UserRoleConverter();
  @override
  UserRole fromJson(String json) {
    final role = UserRole.tryParse(json);
    if (role == null) throw FormatException('Invalid user role: $json');
    return role;
  }

  @override
  String toJson(UserRole object) {
    return object.value;
  }
}

class NullableUserRoleConverter extends JsonConverter<UserRole?, String?> {
  const NullableUserRoleConverter();
  @override
  UserRole? fromJson(String? json) {
    if (json == null) return null;
    final role = UserRole.tryParse(json);
    if (role == null) throw FormatException('Invalid user role: $json');
    return role;
  }

  @override
  String? toJson(UserRole? object) {
    return object?.value;
  }
}
