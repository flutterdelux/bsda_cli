import 'package:archive/archive.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../infrastructure/services/agent_service.dart';
import '../../infrastructure/services/backend_service.dart';
import '../../infrastructure/services/doctor_service.dart';
import '../../infrastructure/services/env_loader_service.dart';
import '../../infrastructure/services/feature_service.dart';
import '../../infrastructure/services/hash_password_service.dart';
import '../../infrastructure/services/helpers/config_service.dart';
import '../../infrastructure/services/helpers/directory_service.dart';
import '../../infrastructure/services/helpers/file_service.dart';
import '../../infrastructure/services/helpers/import_service.dart';
import '../../infrastructure/services/helpers/mason_generator_service.dart';
import '../../infrastructure/services/helpers/operation_report_service.dart';
import '../../infrastructure/services/helpers/process_service.dart';
import '../../infrastructure/services/hurl_service.dart';
import '../../infrastructure/services/maintenance/build_runner_service.dart';
import '../../infrastructure/services/maintenance/fix_import_service.dart';
import '../../infrastructure/services/maintenance/refresh_service.dart';
import '../../infrastructure/services/migration_service.dart';
import '../../infrastructure/services/model_service.dart';
import '../../infrastructure/services/run_service.dart';
import '../../infrastructure/services/seed_service.dart';
import '../../infrastructure/services/sequence_service.dart';
import '../../infrastructure/services/serve_service.dart';
import '../../infrastructure/services/version_service.dart';
import '../cli_logger.dart';

final sl = GetIt.instance;

void configureDependencies() {
  // Helpers
  sl.registerLazySingleton<ZipDecoder>(() => ZipDecoder());
  sl.registerLazySingleton<http.Client>(() => http.Client());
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
      fixImportService: sl(),
    ),
  );
  sl.registerLazySingleton<FeatureService>(
    () => FeatureService(
      fileService: sl(),
      reportService: sl(),
      importService: sl(),
      fixImportService: sl(),
      directoryService: sl(),
    ),
  );
  sl.registerLazySingleton<MigrationService>(
    () => MigrationService(
      directoryService: sl(),
      fileService: sl(),
      reportService: sl(),
      envLoaderService: sl(),
      processService: sl(),
    ),
  );
  sl.registerLazySingleton<SeedService>(
    () => SeedService(
      directoryService: sl(),
      fileService: sl(),
      reportService: sl(),
      envLoaderService: sl(),
      processService: sl(),
    ),
  );
  sl.registerLazySingleton<ModelService>(
    () => ModelService(fileService: sl(), reportService: sl()),
  );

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

  sl.registerLazySingleton<SequenceService>(
    () => SequenceService(
      reportService: sl(),
      fileService: sl(),
      importService: sl(),
      modelService: sl(),
      fixImportService: sl(),
    ),
  );

  sl.registerLazySingleton<RunService>(
    () => RunService(fileService: sl(), processService: sl()),
  );

  sl.registerLazySingleton<EnvLoaderService>(
    () => EnvLoaderService(fileService: sl()),
  );

  sl.registerLazySingleton<ServeService>(
    () => ServeService(envLoaderService: sl(), processService: sl()),
  );
  sl.registerLazySingleton<HurlService>(
    () => HurlService(
      envLoaderService: sl(),
      processService: sl(),
      directoryService: sl(),
      fileService: sl(),
    ),
  );
  sl.registerLazySingleton<DoctorService>(
    () => DoctorService(
      envLoaderService: sl(),
      processService: sl(),
      fileService: sl(),
    ),
  );
  sl.registerLazySingleton<AgentService>(
    () => AgentService(
      fileService: sl(),
      reportService: sl(),
      directoryService: sl(),
      zipDecoder: sl(),
      client: sl(),
    ),
  );
  sl.registerLazySingleton<HashPasswordService>(
    () => HashPasswordService(fileService: sl(), processService: sl()),
  );
}
