import 'package:{{backend_name}}/src/shared/middlewares/role_middleware.dart';
import 'package:{{backend_name}}/src/shared/utils/auth_claims_helper.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const host = 'localhost';
  const port = 8080;
  final baseUrl = 'http://$host:$port';

  group('roleMiddleware', () {
    final handler = const Pipeline()
        .addMiddleware(roleMiddleware(allowedRoles: {UserRole.values.first}))
        .addHandler((_) => Response.ok('allowed'));

    test(''
        'Given a request without user claims in context, '
        'When roleMiddleware handles the request, '
        'Then returns 401 unauthenticated'
        '', () async {
      final request = Request('GET', Uri.parse('$baseUrl/admin'));

      final response = await handler(request);

      expect(response.statusCode, equals(401));
    });

    test(''
        'Given a request with a role not in allowedRoles, '
        'When roleMiddleware handles the request, '
        'Then returns 403 forbidden'
        '', () async {
      final request = Request(
        'GET',
        Uri.parse('$baseUrl/admin'),
        context: {
          AuthClaimsKeys.user: {'sub': 'user-1', 'role': 'CASHIER'},
        },
      );

      final response = await handler(request);

      expect(response.statusCode, equals(403));
    });

    test(''
        'Given a request with an allowed role in lowercase, '
        'When roleMiddleware handles the request, '
        'Then normalizes case and allows the request'
        '', () async {
      final request = Request(
        'GET',
        Uri.parse('$baseUrl/admin'),
        context: {
          AuthClaimsKeys.user: {
            'sub': 'user-1',
            'role': UserRole.values.first.value,
          },
        },
      );

      final response = await handler(request);

      expect(response.statusCode, equals(200));
      expect(await response.readAsString(), equals('allowed'));
    });
  });
}
