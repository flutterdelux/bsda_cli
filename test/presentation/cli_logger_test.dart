import 'package:bsda_cli/presentation/cli_logger.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:test/test.dart';

class _SpyLogger extends Logger {
  final List<String?> infoMessages = [];
  final List<(String? message, String tag)> warnMessages = [];
  final List<String?> errMessages = [];
  String? progressMessage;

  @override
  void info(String? message, {LogStyle? style}) {
    infoMessages.add(message);
  }

  @override
  void warn(String? message, {String tag = 'WARN', LogStyle? style}) {
    warnMessages.add((message, tag));
  }

  @override
  void err(String? message, {LogStyle? style}) {
    errMessages.add(message);
  }

  @override
  Progress progress(String message, {ProgressOptions? options}) {
    progressMessage = message;
    return super.progress(message, options: options);
  }
}

void main() {
  group('CliLogger', () {
    late _SpyLogger spyLogger;
    late CliLogger cliLogger;

    setUp(() {
      spyLogger = _SpyLogger();
      cliLogger = CliLogger(logger: spyLogger);
    });

    test(''
        'Given a message, '
        'When info is called, '
        'Then delegates to logger.info prefixed with info icon'
        '', () {
      cliLogger.info('Loading config');

      expect(spyLogger.infoMessages, hasLength(1));
      expect(spyLogger.infoMessages.first, contains('ℹ'));
      expect(spyLogger.infoMessages.first, contains('Loading config'));
    });

    test(''
        'Given a message, '
        'When success is called, '
        'Then delegates to logger.info prefixed with checkmark icon'
        '', () {
      cliLogger.success('All checks passed');

      expect(spyLogger.infoMessages, hasLength(1));
      expect(spyLogger.infoMessages.first, contains('✔'));
      expect(spyLogger.infoMessages.first, contains('All checks passed'));
    });

    test(''
        'Given a warning message, '
        'When warn is called, '
        'Then delegates to logger.warn with exclamation tag'
        '', () {
      cliLogger.warn('Not inside workspace');

      expect(spyLogger.warnMessages, equals([('Not inside workspace', '!')]));
    });

    test(''
        'Given an error message, '
        'When error is called, '
        'Then delegates to logger.err prefixed with cross icon'
        '', () {
      cliLogger.error('Execution failed');

      expect(spyLogger.errMessages, hasLength(1));
      expect(spyLogger.errMessages.first, contains('✗'));
      expect(spyLogger.errMessages.first, contains('Execution failed'));
    });

    test(''
        'Given a raw log line, '
        'When log is called, '
        'Then passes exact string to logger.info without prefix'
        '', () {
      cliLogger.log('Plain summary line');

      expect(spyLogger.infoMessages, equals(['Plain summary line']));
    });

    test(''
        'Given a progress message, '
        'When progress is called, '
        'Then delegates to logger.progress and returns Progress instance'
        '', () {
      final p = cliLogger.progress('Generating files...');
      p.complete();

      expect(spyLogger.progressMessage, equals('Generating files...'));
    });
  });
}
