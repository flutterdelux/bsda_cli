import 'dart:io';

import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('EnvLoaderService', () {
    late Directory tempDir;
    final fileService = FileService();
    final service = EnvLoaderService(fileService: fileService);

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('env_loader_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(''
        'Given a .env file with comments, blank lines, and quoted values, '
        'When loadFromFile is called, '
        'Then parses key-value pairs and strips surrounding quotes'
        '', () async {
      final envPath = p.join(tempDir.path, '.env');
      await fileService.writeAsString(
        path: envPath,
        content: '''
# Server configuration
PORT=8080
HOST="0.0.0.0"
JWT_SECRET='super_secret_key'

INVALID_LINE_WITHOUT_EQUALS
''',
      );

      final result = await service.loadFromFile(envPath);

      expect(result['PORT'], equals('8080'));
      expect(result['HOST'], equals('0.0.0.0'));
      expect(result['JWT_SECRET'], equals('super_secret_key'));
      expect(result.containsKey('INVALID_LINE_WITHOUT_EQUALS'), isFalse);
    });

    test(''
        'Given a non-existent .env file path, '
        'When loadFromFile is called, '
        'Then falls back gracefully to Platform.environment'
        '', () async {
      final missingPath = p.join(tempDir.path, '.env');

      final result = await service.loadFromFile(missingPath);

      expect(result, isA<Map<String, String>>());
    });
  });
}
