import 'package:shelf/shelf.dart';

import '../utils/auth_claims_helper.dart';
import '../utils/response_helper.dart';

Middleware roleMiddleware({required Set<String> allowedRoles}) {
  final normalizedAllowedRoles = allowedRoles
      .map((role) => role.toUpperCase())
      .toSet();

  return (Handler innerHandler) {
    return (Request request) {
      final role = AuthClaimsHelper.readRoleFromClaims(request);

      if (role == null || role.isEmpty) {
        return ResponseHelper.unauthenticated('Invalid authentication context');
      }

      if (!normalizedAllowedRoles.contains(role.toUpperCase())) {
        return ResponseHelper.forbidden(
          'You do not have permission to perform this action',
        );
      }

      return innerHandler(request);
    };
  };
}
