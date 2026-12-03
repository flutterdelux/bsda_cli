import 'package:path/path.dart' as p;

import '../../core/constants/rules.dart';
import '../../domain/params/backend_param.dart';

abstract final class BackendResolverKeys {
  static const name = 'name';
  static const roles = 'roles';
}

abstract final class BackendResolver {
  static const List<String> _defaultRoles = ['user'];

  static BackendParam resolve(Map<String, dynamic> data, String dirPath) {
    // ============ name ============
    final rawName = data[BackendResolverKeys.name];
    if (rawName == null) {
      throw const FormatException('Backend name is required.');
    }
    if (rawName is! String) {
      throw const FormatException('Backend name must be String type.');
    }

    final backendName = rawName.trim();
    if (!Rules.backendRegExp.hasMatch(backendName)) {
      throw FormatException(
        'Invalid backend name format: "$backendName".\n'
        '${Rules.backendDescription}',
      );
    }

    // ============ roles ============
    final roles = _parseRoles(data[BackendResolverKeys.roles]);

    final backendPath = p.join(dirPath, backendName);

    return BackendParam(
      backendName: backendName,
      backendPath: backendPath,
      roles: roles,
    );
  }

  static List<String> _parseRoles(Object? rawRoles) {
    if (rawRoles == null) {
      return List<String>.from(_defaultRoles);
    }

    final List<String> items;
    if (rawRoles is List) {
      items = rawRoles.map((e) => e.toString()).toList();
    } else if (rawRoles is String) {
      items = rawRoles.split(',');
    } else {
      throw const FormatException(
        'Roles must be a comma-separated string or list.',
      );
    }

    final parsedRoles = items
        .map((role) => role.trim())
        .where((role) => role.isNotEmpty)
        .toSet()
        .toList();

    if (parsedRoles.isEmpty) {
      return List<String>.from(_defaultRoles);
    }

    return parsedRoles;
  }
}
