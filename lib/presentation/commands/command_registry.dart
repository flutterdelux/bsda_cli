import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../../core/constants/cli_info.dart';
import '../cli_logger.dart';
import '../di/injection.dart';
import 'agent_command.dart';
import 'create_command.dart';
import 'doctor_command.dart';
import 'gen/gen_command.dart';
import 'gen/gen_feature_command.dart';
import 'gen/gen_migration_command.dart';
import 'gen/gen_model_command.dart';
import 'gen/gen_seed_command.dart';
import 'gen/gen_sequence_command.dart';
import 'gen/gen_version_command.dart';
import 'hash_password_command.dart';
import 'hurl_command.dart';
import 'maintenance/drb_command.dart';
import 'maintenance/fix_import_command.dart';
import 'migrate_command.dart';
import 'rm/rm_command.dart';
import 'rm/rm_feature_command.dart';
import 'rm/rm_migration_command.dart';
import 'rm/rm_model_command.dart';
import 'rm/rm_seed_command.dart';
import 'rm/rm_sequence_command.dart';
import 'rm/rm_version_command.dart';
import 'run_command.dart';
import 'seed_command.dart';
import 'serve_command.dart';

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
      genSequenceCommand: GenSequenceCommand(
        sequenceService: sl(),
        fileService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      genSeedCommand: GenSeedCommand(
        seedService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
    ),
  );
  runner.addCommand(
    RmCommand(
      rmVersionCommand: RmVersionCommand(
        versionService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      rmFeatureCommand: RmFeatureCommand(
        featureService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      rmModelCommand: RmModelCommand(
        modelService: sl(),
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
      ),
      rmSequenceCommand: RmSequenceCommand(
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
        sequenceService: sl(),
      ),
      rmMigrationCommand: RmMigrationCommand(
        configService: sl(),
        logger: sl(),
        reportService: sl(),
        directoryService: sl(),
        migrationService: sl(),
      ),
      rmSeedCommand: RmSeedCommand(
        seedService: sl(),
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

  runner.addCommand(
    MigrateCommand(
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      configService: sl(),
      migrationService: sl(),
    ),
  );
  runner.addCommand(
    SeedCommand(
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      configService: sl(),
      seedService: sl(),
    ),
  );
  runner.addCommand(
    ServeCommand(
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      configService: sl(),
      serveService: sl(),
    ),
  );
  runner.addCommand(
    HurlCommand(
      configService: sl(),
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
      hurlService: sl(),
    ),
  );
  runner.addCommand(
    DoctorCommand(doctorService: sl(), logger: sl(), directoryService: sl()),
  );
  runner.addCommand(
    AgentCommand(
      agentService: sl(),
      configService: sl(),
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
    ),
  );
  runner.addCommand(
    HashPasswordCommand(
      hashPasswordService: sl(),
      configService: sl(),
      logger: sl(),
      reportService: sl(),
      directoryService: sl(),
    ),
  );
}
