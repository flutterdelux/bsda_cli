import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';

abstract class AssetsHelper {
  static final _log = Logger('AssetsHelper');

  static List<Map<String, dynamic>> loadList({required final String path}) {
    final content = _loadFile(path);
    if (content == null) {
      _log.warning('Warning: $path not found! Fallback to empty list.');
      return [];
    }

    if (content is! List) {
      _log.warning('Warning: $path is not a list! Fallback to empty list.');
      return [];
    }

    return List<Map<String, dynamic>>.from(content);
  }

  static dynamic _loadFile(String path) {
    try {
      final file = File(path);
      if (!file.existsSync()) return null;

      return jsonDecode(file.readAsStringSync());
    } catch (e, stackTrace) {
      _log.severe(
        'Critical error reading internal data at $path.',
        e,
        stackTrace,
      );
      return null;
    }
  }
}
