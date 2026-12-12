import 'package:shelf/shelf.dart';

import '../enums/user_role.dart';

abstract final class AuthClaimsKeys {
  /// `user`
  static const user = 'user';

  /// `user_id`
  static const userId = 'user_id';

  /// `role`
  static const role = 'role';

  /// `tenant_id`
  static const tenantId = 'tenant_id';

  /// `type`
  static const tokenType = 'type';
}

abstract final class AuthClaimsHelper {
  static Map<String, dynamic>? readAuthClaims(Request request) {
    final contextValue = request.context[AuthClaimsKeys.user];

    if (contextValue is Map<String, dynamic>) {
      return contextValue;
    }

    if (contextValue is Map) {
      return contextValue.map((key, value) => MapEntry(key.toString(), value));
    }

    return null;
  }

  static String? readTenantIdFromClaims(Request request) {
    final claims = readAuthClaims(request);
    final tenantId = claims?[AuthClaimsKeys.tenantId];
    return tenantId?.toString();
  }

  static UserRole? readRoleFromClaims(Request request) {
    final claims = readAuthClaims(request);
    final role = claims?[AuthClaimsKeys.role];
    if (role == null) return null;
    return UserRole.tryParse(role.toString());
  }

  static String? readUserIdFromClaims(Request request) {
    final claims = readAuthClaims(request);
    return claims?[AuthClaimsKeys.userId]?.toString();
  }
}
