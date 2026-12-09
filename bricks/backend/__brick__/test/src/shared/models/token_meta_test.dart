import 'package:{{backend_name}}/src/shared/models/token_meta.dart';
import 'package:test/test.dart';

void main() {
  group('TokenMeta', () {
    test(''
        'Given a valid snake_case JSON map, '
        'When fromJson is called, '
        'Then parses into TokenMeta instance'
        '', () {
      final json = {
        'access_token': 'access.token.value',
        'refresh_token': 'refresh.token.value',
        'token_type': 'Bearer',
        'expires_in': 3600,
      };

      final result = TokenMeta.fromJson(json);

      expect(result.accessToken, equals('access.token.value'));
      expect(result.refreshToken, equals('refresh.token.value'));
      expect(result.tokenType, equals('Bearer'));
      expect(result.expiresIn, equals(3600));
    });

    test(''
        'Given a TokenMeta instance, '
        'When toJson is called, '
        'Then serializes into snake_case JSON map'
        '', () {
      const tokenMeta = TokenMeta(
        accessToken: 'access.token.value',
        refreshToken: 'refresh.token.value',
        tokenType: 'Bearer',
        expiresIn: 3600,
      );

      final result = tokenMeta.toJson();

      expect(
        result,
        equals({
          'access_token': 'access.token.value',
          'refresh_token': 'refresh.token.value',
          'token_type': 'Bearer',
          'expires_in': 3600,
        }),
      );
    });
  });
}
