import 'package:get_it/get_it.dart';

import '../../infrastructure/services/backend_service.dart';
import '../../infrastructure/services/crud_service.dart';
import '../../infrastructure/services/feature_service.dart';
import '../../infrastructure/services/helpers/config_service.dart';
import '../../infrastructure/services/helpers/directory_service.dart';
import '../../infrastructure/services/helpers/file_service.dart';
import '../../infrastructure/services/helpers/import_service.dart';
import '../../infrastructure/services/helpers/mason_generator_service.dart';
import '../../infrastructure/services/helpers/operation_report_service.dart';
import '../../infrastructure/services/helpers/process_service.dart';
import '../../infrastructure/services/maintenance/build_runner_service.dart';
import '../../infrastructure/services/maintenance/fix_import_service.dart';
import '../../infrastructure/services/maintenance/refresh_service.dart';
import '../../infrastructure/services/migration_service.dart';
import '../../infrastructure/services/model_service.dart';
import '../../infrastructure/services/run_service.dart';
import '../../infrastructure/services/version_service.dart';
import '../cli_logger.dart';

final sl = GetIt.instance;

void configureDependencies() {
  // Helpers
  sl.registerLazySingleton<CliLogger>(() => CliLogger());
  sl.registerLazySingleton<DirectoryService>(() => DirectoryService());
  sl.registerLazySingleton<FileService>(() => FileService());
  sl.registerLazySingleton<ProcessService>(() => ProcessService());
  sl.registerLazySingleton<OperationReportService>(
    () => OperationReportService(directoryService: sl()),
  );
  sl.registerLazySingleton<ImportService>(
    () => ImportService(fileService: sl()),
  );
  sl.registerLazySingleton<MasonGeneratorService>(
    () => MasonGeneratorService(directoryService: sl(), reportService: sl()),
  );
  sl.registerLazySingleton<ConfigService>(
    () => ConfigService(directoryService: sl(), fileService: sl()),
  );

  // Maintenance
  sl.registerLazySingleton<BuildRunnerService>(
    () => BuildRunnerService(processService: sl()),
  );
  sl.registerLazySingleton<RefreshService>(
    () => RefreshService(processService: sl()),
  );
  sl.registerLazySingleton<FixImportService>(
    () => FixImportService(processService: sl()),
  );

  sl.registerLazySingleton<VersionService>(
    () => VersionService(
      directoryService: sl(),
      fileService: sl(),
      reportService: sl(),
      importService: sl(),
    ),
  );
  sl.registerLazySingleton<FeatureService>(
    () => FeatureService(
      fileService: sl(),
      reportService: sl(),
      importService: sl(),
    ),
  );
  sl.registerLazySingleton<MigrationService>(
    () => MigrationService(
      directoryService: sl(),
      fileService: sl(),
      reportService: sl(),
    ),
  );
  sl.registerLazySingleton<ModelService>(
    () => ModelService(fileService: sl(), reportService: sl()),
  );

  // Workspace
  sl.registerLazySingleton<BackendService>(
    () => BackendService(
      directoryService: sl(),
      reportService: sl(),
      fileService: sl(),
      processService: sl(),
      generatorService: sl(),
      buildRunnerService: sl(),
    ),
  );

  sl.registerLazySingleton<CrudService>(
    () => CrudService(
      fileService: sl(),
      importService: sl(),
      modelService: sl(),
      reportService: sl(),
    ),
  );

  sl.registerLazySingleton<RunService>(
    () => RunService(fileService: sl(), processService: sl()),
  );
}
