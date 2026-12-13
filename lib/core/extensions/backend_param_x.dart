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

  String get migratePath => p.join(backendPath, 'bin', 'migrate.dart');
  String get rmMigratePath => p.join(backendPath, 'bin', 'rm_migrate.dart');
  String get seedPath => p.join(backendPath, 'bin', 'seed.dart');
  String get rmSeedPath => p.join(backendPath, 'bin', 'rm_seed.dart');
  String get serverPath => p.join(backendPath, 'bin', 'server.dart');

  String get srcPath => p.join(backendPath, 'lib', 'src');
  String get sharedPath => p.join(srcPath, 'shared');
  String get sharedEnumsPath => p.join(sharedPath, 'enums');
  String get sharedMiddlewaresPath => p.join(sharedPath, 'middlewares');
  String get sharedModelsPath => p.join(sharedPath, 'models');
  String get sharedUtilPath => p.join(sharedPath, 'utils');
  String get sharedValidatorPath => p.join(sharedPath, 'validators');
  String get sharedErrorPath => p.join(sharedPath, 'errors');

  String get dateTimeConverterPath =>
      p.join(sharedPath, 'converters', 'date_time_converter.dart');
  String get doubleConverterPath =>
      p.join(sharedPath, 'converters', 'double_converter.dart');
  String get userRoleConverterPath =>
      p.join(sharedPath, 'converters', 'user_role_converter.dart');

  String get userRolePath => p.join(sharedPath, 'enums', 'user_role.dart');

  String get databaseErrorHelperPath =>
      p.join(sharedPath, 'databases', 'database_error_helper.dart');
  String get databaseClientPath =>
      p.join(sharedPath, 'databases', 'database_client.dart');

  String get assetHelperPath => p.join(sharedUtilPath, 'assets_helper.dart');
  String get authClaimsHelperPath =>
      p.join(sharedUtilPath, 'auth_claims_helper.dart');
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

  String get appExceptionPath => p.join(sharedErrorPath, 'app_exception.dart');

  String get hurlPath => p.join(backendPath, 'test', 'hurl');
}
