import '../../core/constants/rules.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/seed_param.dart';

abstract final class SeedResolverKeys {
  /// `seed`
  static const seed = 'seed';
}

abstract final class SeedResolver {
  static SeedParam resolve({
    required Map<String, dynamic> data,
    required BackendParam backend,
  }) {
    final rawSeed = data[SeedResolverKeys.seed];
    if (rawSeed == null) {
      throw const FormatException('Seed name is required.');
    }
    if (rawSeed is! String) {
      throw const FormatException('Seed name must be String type.');
    }

    final seedName = rawSeed.trim();
    if (!Rules.seedRegExp.hasMatch(seedName)) {
      throw FormatException(
        'Invalid seed name format: "$seedName". ${Rules.seedDescription}',
      );
    }

    return SeedParam.fromBackend(backend: backend, seedName: seedName);
  }
}
