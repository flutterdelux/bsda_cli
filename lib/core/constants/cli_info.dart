import 'package:mason/mason.dart';

abstract final class CliInfo {
  static const name = 'bsda';
  static const version = '1.0.0';
  static const description = 'Backend Sequence Driven Architecture CLI';
  static const dartSdk = '^3.10.7';

  /// 3.10.7
  static final dartVersion = Version(3, 10, 7);

  static const bsdaDirName = '.bsda';
  static const configFileName = 'config.yaml';
  static const runFileName = 'run.sh';
}
