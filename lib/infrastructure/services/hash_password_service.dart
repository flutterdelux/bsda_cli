import 'package:path/path.dart' as p;

import '../../domain/params/backend_param.dart';
import 'helpers/file_service.dart';
import 'helpers/process_service.dart';

class HashPasswordService {
  final FileService _fileService;
  final ProcessService _processService;

  const HashPasswordService({
    required FileService fileService,
    required ProcessService processService,
  }) : _fileService = fileService,
       _processService = processService;

  Future<String> generateHash({
    required BackendParam backend,
    required String plainPassword,
  }) async {
    final scriptPath = p.join(backend.backendPath, 'bin', 'hash_password.dart');

    if (!await _fileService.exists(scriptPath)) {
      throw Exception(
        'Runner script not found at bin/hash_password.dart. '
        'Ensure your backend project includes bin/hash_password.dart.',
      );
    }

    final result = await _processService.run('dart', [
      'run',
      'bin/hash_password.dart',
      plainPassword,
    ], backend.backendPath);

    if (result.exitCode != 0) {
      final errorOutput = result.stderr.toString().trim().isNotEmpty
          ? result.stderr.toString().trim()
          : result.stdout.toString().trim();
      throw Exception(
        errorOutput.isNotEmpty
            ? errorOutput
            : 'bin/hash_password.dart exited with code ${result.exitCode}.',
      );
    }

    return result.stdout.toString().trim();
  }
}
