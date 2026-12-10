import '../../core/constants/rules.dart';
import '../../core/extensions/arg_results_x.dart';
import '../../infrastructure/services/backend_service.dart';
import '../../infrastructure/services/helpers/directory_service.dart';
import '../../infrastructure/services/helpers/operation_report_service.dart';
import '../cli_logger.dart';
import '../resolvers/backend_resolver.dart';
import 'wrapper/base_command.dart';

class CreateCommand extends BaseCommand {
  final BackendService _backendService;
  final CliLogger _logger;
  final OperationReportService _reportService;
  final DirectoryService _directoryService;

  CreateCommand({
    required BackendService backendService,
    required CliLogger logger,
    required OperationReportService reportService,
    required DirectoryService directoryService,
  }) : _backendService = backendService,
       _logger = logger,
       _reportService = reportService,
       _directoryService = directoryService {
    argParser.addOption(
      BackendResolverKeys.roles,
      help: 'Roles, e.g. user, admin.',
    );
    argParser.addFlag(
      BackendResolverKeys.withDrb,
      negatable: false,
      help: 'Indicates if run build_runner after created.',
    );
    argParser.addFlag(
      BackendResolverKeys.withExample,
      negatable: false,
      help: 'Indicates if run.sh filled with example.',
    );
  }

  @override
  String get name => 'create';

  @override
  String get description =>
      'Create a new BSDA workspace and Shelf backend project.';

  @override
  String get invocation =>
      'bsda $name <backend_name> [--roles "<role_1>,<role_2>"] [--drb] [--example]';

  @override
  Future<int> run() async {
    final rest = argResults?.rest ?? [];
    if (rest.isEmpty) {
      usageException(
        'Please provide a backend name (e.g., bsda create api_server).',
      );
    }

    if (rest.length > 1) {
      _logger.error(
        'Invalid backend name: $rest.\n'
        '${Rules.backendDescription}',
      );
      return errorUsage;
    }

    final data = {
      BackendResolverKeys.name: rest.first,
      ...?argResults?.toMap(),
    };
    final param = BackendResolver.resolve(
      data: data,
      dirPath: _directoryService.currentPath,
    );

    if (await _directoryService.exists(param.backendPath)) {
      _logger.error('Backend already exists at ${param.backendPath}.');
      return errorUsage;
    }

    final progress = _logger.progress('Generate backend Project');

    try {
      await _backendService.generate(
        backend: param,
        onProgress: (message) => progress.update(message),
      );

      progress.complete('Backend "${param.backendName}" created successfully!');
      _reportService.generateReport(operationLabel: 'Backend Creation Report.');
      return 0;
    } catch (e) {
      progress.fail('Failed to create backend "${param.backendName}": $e');
      return 1;
    }
  }
}
