import 'package:mason_logger/mason_logger.dart';

class CliLogger {
  static const _char = (info: 'ℹ', success: '✔', warn: '!', error: '✗');

  final Logger _logger;

  CliLogger({Logger? logger}) : _logger = logger ?? Logger();

  Progress progress(String message) {
    return _logger.progress(message);
  }

  void info(String message) {
    _logger.info('${lightBlue.wrap(_char.info)} $message');
  }

  void success(String message) {
    _logger.info('${green.wrap(_char.success)} $message');
  }

  void warn(String message) {
    _logger.warn(message, tag: _char.warn);
  }

  void error(String message) {
    _logger.err('${red.wrap(_char.error)} $message');
  }

  void log(String s) {
    _logger.info(s);
  }
}
