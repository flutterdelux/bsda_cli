import 'dart:io';

class ProcessService {
  Future<ProcessResult> run(
    String executable,
    List<String> arguments,
    String workingDirPath,
  ) async {
    final result = await Process.run(
      executable,
      arguments,
      workingDirectory: workingDirPath,
      runInShell: true,
    );

    if (result.exitCode != 0) {
      throw Exception(
        'Failed to execute command: $executable ${arguments.join(' ')}\n${result.stderr}',
      );
    }

    return result;
  }

  Future<void> runStream(
    String executable,
    List<String> arguments,
    String workingDirPath, {
    Map<String, String>? environment,
  }) async {
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirPath,
      environment: environment,
      mode: ProcessStartMode.inheritStdio,
    );

    final exitCode = await process.exitCode;
    if (exitCode != 0) {
      throw Exception(
        'Failed to execute command: $executable ${arguments.join(' ')} (exit code: $exitCode)',
      );
    }
  }
}
