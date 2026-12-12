import 'package:shelf/shelf.dart';

import '../enums/user_role.dart';
import '../utils/auth_claims_helper.dart';
import '../utils/response_helper.dart';

Middleware roleMiddleware({required Set<UserRole> allowedRoles}) {
  return (Handler innerHandler) {
    return (Request request) {
      final role = AuthClaimsHelper.readRoleFromClaims(request);

      if (role == null) {
        return ResponseHelper.unauthenticated();
      }

      if (!allowedRoles.contains(role)) {
        return ResponseHelper.forbidden();
      }

      return innerHandler(request);
    };
  };
}
