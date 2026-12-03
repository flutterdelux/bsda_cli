import 'package:path/path.dart' as p;

import '../../domain/params/backend_param.dart';
import '../constants/cli_info.dart';

extension BackendParamX on BackendParam {
  String get configPath =>
      p.join(backendPath, CliInfo.bsdaDirName, CliInfo.configFileName);
  String get relativeConfigPath => p.relative(configPath, from: backendPath);

  String get runPath =>
      p.join(backendPath, CliInfo.bsdaDirName, CliInfo.runFileName);
  String get relativeRunPath => p.relative(runPath, from: backendPath);

  String get srcPath => p.join(backendPath, 'lib', 'src');
  String get sharedPath => p.join(srcPath, 'shared');
  String get sharedEnumsPath => p.join(sharedPath, 'enums');
  String get sharedMiddlewaresPath => p.join(sharedPath, 'middlewares');
  String get sharedModelsPath => p.join(sharedPath, 'models');
  String get sharedUtilPath => p.join(sharedPath, 'utils');
  String get sharedValidatorPath => p.join(sharedUtilPath, 'validators');
}
