import 'dart:convert';
import 'dart:io';

abstract class AssetsHelper {
  static List<Map<String, dynamic>> loadList({required final String path}) {
    final content = _loadFile(path);
    if (content == null) {
      print('Warning: $path not found! Fallback to empty list.');
      return [];
    }

    if (content is! List) {
      print('Warning: $path is not a list! Fallback to empty list.');
      return [];
    }

    return List<Map<String, dynamic>>.from(content);
  }
}

dynamic _loadFile(String path) {
  try {
    final file = File(path);
    if (!file.existsSync()) return null;

    return jsonDecode(file.readAsStringSync());
  } catch (e) {
    print('Critical Error reading internal Data: $e');
    return null;
  }
}
