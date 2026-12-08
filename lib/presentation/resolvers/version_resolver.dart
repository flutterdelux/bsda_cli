import '../../core/constants/rules.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/version_param.dart';

abstract final class VersionResolverKeys {
  /// `ver`
  static const version = 'ver';
}

abstract final class VersionResolver {
  static VersionParam resolve({
    required Map<String, dynamic> data,
    required BackendParam backend,
  }) {
    final rawVersion = data[VersionResolverKeys.version];
    if (rawVersion == null) {
      throw const FormatException('Version name is required (e.g., v1).');
    }
    if (rawVersion is! String) {
      throw const FormatException('Version name must be String type.');
    }

    final versionName = rawVersion.trim().toLowerCase();
    if (!Rules.versionRegExp.hasMatch(versionName)) {
      throw FormatException(
        'Invalid version format: "$versionName". '
        'Must match pattern like "v1", "v2", etc.',
      );
    }

    return VersionParam.fromBackend(backend: backend, versionName: versionName);
  }
}
