import 'package:collection/collection.dart';

enum UserRole {
  {{{role_entries}}}

  final String value;

  const UserRole(this.value);

  static UserRole? tryParse(String role) {
    return values.firstWhereOrNull((e) => e.value == role.toUpperCase());
  }
  {{{role_getters}}}
}
