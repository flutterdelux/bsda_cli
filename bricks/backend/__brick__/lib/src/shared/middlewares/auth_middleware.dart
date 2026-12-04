import 'package:shelf/shelf.dart';

import '../utils/auth_claims_helper.dart';
import '../utils/jwt_service.dart';
import '../utils/response_helper.dart';

Middleware authMiddleware() {
  return (Handler innerHandler) {
    return (Request request) {
      final authHeader = request.headers['Authorization'];

      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return ResponseHelper.unauthenticated();
      }

      final token = authHeader.substring(7);
      final jwt = JwtService.verifyToken(token);

      if (jwt == null || jwt.payload[AuthClaimsKeys.tokenType] != 'access') {
        return ResponseHelper.unauthenticated();
      }

      final updatedRequest = request.change(
        context: {AuthClaimsKeys.user: jwt.payload},
      );
      return innerHandler(updatedRequest);
    };
  };
}
