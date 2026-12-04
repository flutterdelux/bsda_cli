import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../../core/constants/cli_info.dart';
import '../cli_logger.dart';
import '../di/injection.dart';
import 'create_command.dart';
import 'gen_command.dart';
import 'gen_crud_command.dart';
import 'gen_feature_command.dart';
import 'gen_migration_command.dart';
import 'gen_model_command.dart';
import 'gen_version_command.dart';
import 'maintenance/drb_command.dart';
import 'maintenance/fix_import_command.dart';
import 'run_command.dart';

bool checkVersionFlag(ArgResults parsedArgs, CliLogger logger) {
  if (parsedArgs.flag('version')) {
    logger.log('${CliInfo.name} version: ${CliInfo.version}');
    return true; // Indicates that the version has been processed
  }
  return false;
}

void registerCommands(CommandRunner<int> runner) {
  runner.argParser.addFlag(
    'version',
    negatable: false,
    help: 'Print the tool version.',
  );

  runner.addCommand(
    CreateCommand(
      logger: sl(),
      reportService: sl(),
      backendService: sl(),
      directoryService: sl(),
    ),
  );
  runner.addCommand(
    GenCommand(
      genVersionCommand: GenVersionCommand(
        versionService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      genFeatureCommand: GenFeatureCommand(
        featureService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      genMigrationCommand: GenMigrationCommand(
        migrationService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      genModelCommand: GenModelCommand(
        modelService: sl(),
        fileService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      genCrudCommand: GenCrudCommand(
        crudService: sl(),
        fileService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
    ),
  );

  runner.addCommand(
    DrbCommand(
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      configService: sl(),
      buildRunnerService: sl(),
    ),
  );
  runner.addCommand(
    FixImportCommand(
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      configService: sl(),
      fixImportService: sl(),
    ),
  );

  runner.addCommand(
    RunCommand(
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      runService: sl(),
      configService: sl(),
    ),
  );
}
