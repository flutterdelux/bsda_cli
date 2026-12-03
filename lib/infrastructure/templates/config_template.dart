import '../../core/constants/cli_info.dart';
import '../../domain/params/backend_param.dart';

abstract final class ConfigTemplate {
  static String buildConfig({required String backendName}) {
    return '''
name: $backendName
bsda_cli: "${CliInfo.version}"
dart_sdk: ${CliInfo.dartSdk}
''';
  }

  static String buildRun(BackendParam backend) {
    return '''
#!/bin/bash
set -e
''';
  }
}
