import '../../domain/params/backend_param.dart';
import '../../infrastructure/services/hash_password_service.dart';
import 'wrapper/workspace_guard_command.dart';

class HashPasswordCommand extends WorkspaceGuardCommand {
  final HashPasswordService _hashPasswordService;

  HashPasswordCommand({
    required HashPasswordService hashPasswordService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _hashPasswordService = hashPasswordService;

  @override
  String get name => 'hash-password';

  @override
  String get description =>
      'Generates a secure PBKDF2 password hash using the backend runner.';

  @override
  String get invocation => 'bsda $name "<plain_password>"';

  @override
  Future<int> handle(BackendParam backend) async {
    final rest = argResults?.rest ?? [];

    if (rest.isEmpty || rest.first.isEmpty) {
      logger.error('Missing plain password argument.');
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    if (rest.length > 1) {
      logger.error(
        'Too many arguments. Wrap passwords containing spaces in quotes.',
      );
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final plainPassword = rest.first;
    final progress = logger.progress('Generating password hash...');

    try {
      final hashed = await _hashPasswordService.generateHash(
        backend: backend,
        plainPassword: plainPassword,
      );

      progress.complete('Password hash generated successfully:');
      logger.log(hashed);

      return successCode;
    } catch (e) {
      progress.fail('Failed to generate password hash: $e');
      return errorSystem;
    }
  }
}
