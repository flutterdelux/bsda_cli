import '../../core/constants/cli_info.dart';

class ConfigModel {
  final String backendName;
  final String backendPath;
  final String cliVersion;
  final String dartSdk;

  const ConfigModel({
    required this.backendName,
    required this.backendPath,
    required this.cliVersion,
    this.dartSdk = CliInfo.dartSdk,
  });
}
