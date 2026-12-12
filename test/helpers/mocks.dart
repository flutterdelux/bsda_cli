import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:bsda_cli/domain/params/feature_param.dart';
import 'package:bsda_cli/domain/params/hurl_param.dart';
import 'package:bsda_cli/domain/params/migration_param.dart';
import 'package:bsda_cli/domain/params/model_param.dart';
import 'package:bsda_cli/domain/params/seed_param.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';
import 'package:bsda_cli/domain/params/version_param.dart';
import 'package:bsda_cli/infrastructure/services/backend_service.dart';
import 'package:bsda_cli/infrastructure/services/doctor_service.dart';
import 'package:bsda_cli/infrastructure/services/env_loader_service.dart';
import 'package:bsda_cli/infrastructure/services/feature_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/config_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/directory_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/file_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/import_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/mason_generator_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/operation_report_service.dart';
import 'package:bsda_cli/infrastructure/services/helpers/process_service.dart';
import 'package:bsda_cli/infrastructure/services/hurl_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/build_runner_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/fix_import_service.dart';
import 'package:bsda_cli/infrastructure/services/maintenance/refresh_service.dart';
import 'package:bsda_cli/infrastructure/services/migration_service.dart';
import 'package:bsda_cli/infrastructure/services/model_service.dart';
import 'package:bsda_cli/infrastructure/services/run_service.dart';
import 'package:bsda_cli/infrastructure/services/seed_service.dart';
import 'package:bsda_cli/infrastructure/services/sequence_service.dart';
import 'package:bsda_cli/infrastructure/services/serve_service.dart';
import 'package:bsda_cli/infrastructure/services/version_service.dart';
import 'package:bsda_cli/presentation/cli_logger.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:mocktail/mocktail.dart';

// Presentation
class MockCliLogger extends Mock implements CliLogger {}

class MockProgress extends Mock implements Progress {}

// Helpers & Maintenance Services
class MockConfigService extends Mock implements ConfigService {}

class MockDirectoryService extends Mock implements DirectoryService {}

class MockFileService extends Mock implements FileService {}

class MockImportService extends Mock implements ImportService {}

class MockMasonGeneratorService extends Mock implements MasonGeneratorService {}

class MockOperationReportService extends Mock
    implements OperationReportService {}

class MockProcessService extends Mock implements ProcessService {}

class MockEnvLoaderService extends Mock implements EnvLoaderService {}

class MockBuildRunnerService extends Mock implements BuildRunnerService {}

class MockFixImportService extends Mock implements FixImportService {}

class MockRefreshService extends Mock implements RefreshService {}

// Domain Services
class MockBackendService extends Mock implements BackendService {}

class MockVersionService extends Mock implements VersionService {}

class MockFeatureService extends Mock implements FeatureService {}

class MockModelService extends Mock implements ModelService {}

class MockSequenceService extends Mock implements SequenceService {}

class MockMigrationService extends Mock implements MigrationService {}

class MockSeedService extends Mock implements SeedService {}

class MockHurlService extends Mock implements HurlService {}

class MockDoctorService extends Mock implements DoctorService {}

class MockRunService extends Mock implements RunService {}

class MockServeService extends Mock implements ServeService {}

void registerCommonFallbackValues() {
  const backend = BackendParam(backendName: 'app', backendPath: '/tmp/app');
  const version = VersionParam(
    backendName: 'app',
    backendPath: '/tmp/app',
    versionName: 'v1',
  );
  const feature = FeatureParam(
    backendName: 'app',
    backendPath: '/tmp/app',
    versionName: 'v1',
    featureName: 'note',
  );

  registerFallbackValue(backend);
  registerFallbackValue(version);
  registerFallbackValue(feature);
  registerFallbackValue(
    ModelParam.fromFeature(
      feature: feature,
      modelName: 'note',
      props: const [],
    ),
  );
  registerFallbackValue(
    const SequenceParam(
      backendName: 'app',
      backendPath: '/tmp/app',
      versionName: 'v1',
      featureName: 'note',
      sequenceName: 'get_note',
      action: HttpAction.get,
      routePath: '/notes',
      isList: false,
    ),
  );
  registerFallbackValue(
    MigrationParam.fromBackend(backend: backend, migrationName: 'init'),
  );
  registerFallbackValue(
    SeedParam.fromBackend(backend: backend, seedName: 'init'),
  );
  registerFallbackValue(HurlParam.fromBackend(backend: backend));
}
