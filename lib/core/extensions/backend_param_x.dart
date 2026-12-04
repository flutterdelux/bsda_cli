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

  String get assetHelperPath => p.join(sharedUtilPath, 'assets_helper.dart');
  String get authClaimsHelperPath =>
      p.join(sharedUtilPath, 'auth_claims_helper.dart');
  String get dataabseErrorHelperPath =>
      p.join(sharedUtilPath, 'database_error_helper.dart');
  String get databaseServicePath =>
      p.join(sharedUtilPath, 'database_service.dart');
  String get envHelperPath => p.join(sharedUtilPath, 'env_helper.dart');
  String get jwtServicePath => p.join(sharedUtilPath, 'jwt_service.dart');
  String get responseHelperPath =>
      p.join(sharedUtilPath, 'response_helper.dart');

  String get fieldValidatorPath =>
      p.join(sharedValidatorPath, 'field_validator.dart');
  String get queryValidatorPath =>
      p.join(sharedValidatorPath, 'query_validator.dart');
  String get requestValidatorPath =>
      p.join(sharedValidatorPath, 'request_validator.dart');
  String get validationRulePath =>
      p.join(sharedValidatorPath, 'validation_rule.dart');
  String get validatorRegexPath =>
      p.join(sharedValidatorPath, 'validator_regex.dart');
}
