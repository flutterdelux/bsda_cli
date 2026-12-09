import 'package:{{backend_name}}/src/shared/utils/auth_claims_helper.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const host = 'localhost';
  const port = 8080;
  final baseUrl = 'http://$host:$port';

  group('AuthClaimsHelper', () {
    test(''
        'Given a request without user claims in context, '
        'When readAuthClaims is called, '
        'Then returns null'
        '', () {
      final request = Request('GET', Uri.parse('$baseUrl/notes'));

      expect(AuthClaimsHelper.readAuthClaims(request), isNull);
      expect(AuthClaimsHelper.readUserIdFromClaims(request), isNull);
      expect(AuthClaimsHelper.readRoleFromClaims(request), isNull);
      expect(AuthClaimsHelper.readTenantIdFromClaims(request), isNull);
    });

    test(''
        'Given a request with user claims in context, '
        'When claim readers are called, '
        'Then extracts userId, role, and tenantId accurately'
        '', () {
      final request = Request(
        'GET',
        Uri.parse('$baseUrl/notes'),
        context: {
          AuthClaimsKeys.user: {
            AuthClaimsKeys.userId: 'user-123',
            AuthClaimsKeys.role: 'ADMIN',
            AuthClaimsKeys.tenantId: 'tenant-99',
          },
        },
      );

      expect(
        AuthClaimsHelper.readUserIdFromClaims(request),
        equals('user-123'),
      );
      expect(AuthClaimsHelper.readRoleFromClaims(request), equals('ADMIN'));
      expect(
        AuthClaimsHelper.readTenantIdFromClaims(request),
        equals('tenant-99'),
      );
    });
  });
}
