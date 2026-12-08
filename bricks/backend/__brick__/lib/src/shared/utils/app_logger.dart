import 'dart:io';

import 'package:logging/logging.dart';

import 'env_helper.dart';

abstract final class AppLogger {
  static bool _initialized = false;

  static void init() {
    if (_initialized) return;
    _initialized = true;

    Logger.root.level = EnvHelper.isProd ? Level.INFO : Level.ALL;

    Logger.root.onRecord.listen((record) {
      final time = record.time.toUtc().toIso8601String();
      final line =
          '$time [${record.level.name}] [${record.loggerName}] ${record.message}';

      if (record.level >= Level.SEVERE) {
        stderr.writeln(line);
        if (record.error != null) {
          stderr.writeln('  Cause: ${record.error}');
        }
        if (record.stackTrace != null) {
          stderr.writeln('  StackTrace:\n${record.stackTrace}');
        }
      } else {
        stdout.writeln(line);
      }
    });
  }
}
