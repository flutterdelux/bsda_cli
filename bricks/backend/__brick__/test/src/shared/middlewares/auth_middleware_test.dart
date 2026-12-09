import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:{{backend_name}}/src/shared/middlewares/auth_middleware.dart';
import 'package:{{backend_name}}/src/shared/utils/auth_claims_helper.dart';
import 'package:{{backend_name}}/src/shared/utils/env_helper.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  const host = 'localhost';
  const port = 8080;
  final baseUrl = 'http://$host:$port';

  group('authMiddleware', () {
    final handler = const Pipeline().addMiddleware(authMiddleware()).addHandler(
      (request) {
        final user = request.context[AuthClaimsKeys.user] as Map?;
        return Response.ok('user:${user?['sub']}');
      },
    );

    test(''
        'Given a request without Authorization header, '
        'When authMiddleware handles the request, '
        'Then returns 401 unauthenticated'
        '', () async {
      final request = Request('GET', Uri.parse('$baseUrl/notes'));

      final response = await handler(request);

      expect(response.statusCode, equals(401));
    });

    test(''
        'Given a request with non-Bearer Authorization header, '
        'When authMiddleware handles the request, '
        'Then returns 401 unauthenticated'
        '', () async {
      final request = Request(
        'GET',
        Uri.parse('$baseUrl/notes'),
        headers: {'Authorization': 'Basic abc123'},
      );

      final response = await handler(request);

      expect(response.statusCode, equals(401));
    });

    test(''
        'Given a request with an invalid JWT token, '
        'When authMiddleware handles the request, '
        'Then returns 401 unauthenticated'
        '', () async {
      final request = Request(
        'GET',
        Uri.parse('$baseUrl/notes'),
        headers: {'Authorization': 'Bearer invalid.jwt.token'},
      );

      final response = await handler(request);

      expect(response.statusCode, equals(401));
    });

    test(''
        'Given a request with a refresh token instead of access token, '
        'When authMiddleware handles the request, '
        'Then returns 401 unauthenticated'
        '', () async {
      final refreshToken = JWT({
        'sub': 'user-1',
        AuthClaimsKeys.tokenType: 'refresh',
      }).sign(SecretKey(EnvHelper.jwtSecret));

      final request = Request(
        'GET',
        Uri.parse('$baseUrl/notes'),
        headers: {'Authorization': 'Bearer $refreshToken'},
      );

      final response = await handler(request);

      expect(response.statusCode, equals(401));
    });

    test(''
        'Given a request with a valid access token, '
        'When authMiddleware handles the request, '
        'Then attaches user claims to request context and calls innerHandler'
        '', () async {
      final accessToken = JWT({
        'sub': 'user-1',
        AuthClaimsKeys.tokenType: 'access',
      }).sign(SecretKey(EnvHelper.jwtSecret));

      final request = Request(
        'GET',
        Uri.parse('$baseUrl/notes'),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      final response = await handler(request);

      expect(response.statusCode, equals(200));
      expect(await response.readAsString(), equals('user:user-1'));
    });
  });
}
