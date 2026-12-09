import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

import 'auth_claims_helper.dart';
import 'env_helper.dart';

abstract final class JwtHelper {
  static const type = 'Bearer';
  static const accessTokenExpiry = Duration(hours: 1);
  static const refreshTokenExpiry = Duration(days: 30);

  static final _secretKey = EnvHelper.jwtSecret;

  static String generateAccessToken({
    required String userId,
    String? tenantId,
    required String role,
  }) {
    final jwt = JWT({
      AuthClaimsKeys.userId: userId,
      AuthClaimsKeys.tenantId: tenantId,
      AuthClaimsKeys.role: role,
      AuthClaimsKeys.tokenType: 'access',
    });

    return jwt.sign(SecretKey(_secretKey), expiresIn: accessTokenExpiry);
  }

  static String generateRefreshToken({required String userId}) {
    final jwt = JWT({
      AuthClaimsKeys.userId: userId,
      AuthClaimsKeys.tokenType: 'refresh',
    });

    return jwt.sign(SecretKey(_secretKey), expiresIn: refreshTokenExpiry);
  }

  static JWT? verifyToken(String token) {
    try {
      return JWT.verify(token, SecretKey(_secretKey));
    } catch (e) {
      return null;
    }
  }
}
