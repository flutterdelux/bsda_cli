import 'package:shelf/shelf.dart';

import '../utils/auth_claims_helper.dart';
import '../utils/jwt_service.dart';
import '../utils/response_helper.dart';

Middleware authMiddleware() {
  return (Handler innerHandler) {
    return (Request request) {
      final authHeader = request.headers['Authorization'];

      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return ResponseHelper.unauthenticated(
          'Missing or invalid Authorization header',
        );
      }

      final token = authHeader.substring(7);
      final jwt = JwtService.verifyToken(token);
      if (jwt == null || jwt.payload['type'] != 'access') {
        return ResponseHelper.unauthenticated(
          'Invalid or expired access token',
        );
      }

      final updatedRequest = request.change(
        context: {AuthClaimsKeys.user: jwt.payload},
      );
      return innerHandler(updatedRequest);
    };
  };
}
