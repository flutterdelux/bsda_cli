import 'dart:io';

import 'helpers/file_service.dart';

class EnvLoaderService {
  final FileService _fileService;

  const EnvLoaderService({required FileService fileService})
    : _fileService = fileService;

  Future<Map<String, String>> loadFromFile(String envFilePath) async {
    final env = Map<String, String>.from(Platform.environment);
    if (!await _fileService.exists(envFilePath)) {
      return env;
    }

    final lines = await _fileService.readAsLines(envFilePath);
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      final eqIndex = line.indexOf('=');
      if (eqIndex <= 0) continue;

      final key = line.substring(0, eqIndex).trim();
      String value = line.substring(eqIndex + 1).trim();

      if ((value.startsWith('"') && value.endsWith('"')) ||
          (value.startsWith("'") && value.endsWith("'"))) {
        value = value.substring(1, value.length - 1);
      }

      env[key] = value;
    }

    return env;
  }
}
