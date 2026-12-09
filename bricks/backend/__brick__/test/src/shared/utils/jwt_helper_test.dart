import 'package:{{backend_name}}/src/shared/utils/auth_claims_helper.dart';
import 'package:{{backend_name}}/src/shared/utils/jwt_helper.dart';
import 'package:test/test.dart';

void main() {
  group('JwtHelper', () {
    test(''
        'Given userId, tenantId, and role, '
        'When generateAccessToken and verifyToken are called, '
        'Then produces a valid access token with matching claims'
        '', () {
      final token = JwtHelper.generateAccessToken(
        userId: 'user-1',
        tenantId: 'tenant-1',
        role: 'ADMIN',
      );

      final verified = JwtHelper.verifyToken(token);

      expect(verified, isNotNull);
      expect(verified!.payload[AuthClaimsKeys.userId], equals('user-1'));
      expect(verified.payload[AuthClaimsKeys.tenantId], equals('tenant-1'));
      expect(verified.payload[AuthClaimsKeys.role], equals('ADMIN'));
      expect(verified.payload[AuthClaimsKeys.tokenType], equals('access'));
    });

    test(''
        'Given userId, '
        'When generateRefreshToken and verifyToken are called, '
        'Then produces a valid refresh token with type refresh'
        '', () {
      final token = JwtHelper.generateRefreshToken(userId: 'user-1');

      final verified = JwtHelper.verifyToken(token);

      expect(verified, isNotNull);
      expect(verified!.payload[AuthClaimsKeys.userId], equals('user-1'));
      expect(verified.payload[AuthClaimsKeys.tokenType], equals('refresh'));
    });

    test(''
        'Given a tampered or invalid token string, '
        'When verifyToken is called, '
        'Then returns null'
        '', () {
      final verified = JwtHelper.verifyToken('invalid.jwt.token');

      expect(verified, isNull);
    });
  });
}
