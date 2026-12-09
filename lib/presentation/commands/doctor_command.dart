import '../../infrastructure/services/doctor_service.dart';
import '../../infrastructure/services/helpers/directory_service.dart';
import '../cli_logger.dart';
import 'wrapper/base_command.dart';

class DoctorCommand extends BaseCommand {
  final DoctorService _doctorService;
  final CliLogger _logger;
  final DirectoryService _directoryService;

  DoctorCommand({
    required DoctorService doctorService,
    required CliLogger logger,
    required DirectoryService directoryService,
  }) : _doctorService = doctorService,
       _logger = logger,
       _directoryService = directoryService;

  @override
  String get name => 'doctor';

  @override
  String get description =>
      'Check environment readiness (Dart, Docker, Hurl, .env, and PostgreSQL).';

  @override
  String get invocation => 'bsda doctor';

  @override
  Future<int> run() async {
    _logger.info('Running BSDA environment diagnostics...\n');

    final checks = await _doctorService.runDiagnostics(
      workingDir: _directoryService.currentPath,
    );

    var hasFailure = false;
    for (final item in checks) {
      if (!item.passed) {
        hasFailure = true;
        _logger.error('${item.title}: ${item.detail}');
      } else if (item.isWarning) {
        _logger.warn('${item.title}: ${item.detail}');
      } else {
        _logger.success('${item.title}: ${item.detail}');
      }
    }

    _logger.log('');
    if (hasFailure) {
      _logger.error('Doctor found issues that need attention.');
      return errorSystem;
    }

    _logger.success('All critical checks passed! Ready to develop.');
    return successCode;
  }
}
