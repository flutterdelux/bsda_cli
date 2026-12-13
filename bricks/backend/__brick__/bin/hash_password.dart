import 'dart:io';

import 'package:{{backend_name}}/src/shared/utils/app_logger.dart';
import 'package:{{backend_name}}/src/shared/utils/password_hasher.dart';
import 'package:logging/logging.dart';

Future<void> main(List<String> args) async {
  AppLogger.init();
  final log = Logger('HashPassword');

  if (args.isEmpty || args.first.isEmpty) {
    log.severe('Usage: dart run bin/hash_password.dart "<plain_password>"');
    exitCode = 64;
    return;
  }

  if (args.length > 1) {
    log.severe(
      'Too many arguments. Wrap passwords containing spaces in quotes: '
      'dart run bin/hash_password.dart "<plain_password>"',
    );
    exitCode = 64;
    return;
  }

  try {
    const hasher = PasswordHasher();
    final hashed = hasher.hash(args.first);

    stdout.writeln(hashed);
  } catch (e, stackTrace) {
    log.severe('Failed to generate password hash.', e, stackTrace);
    exitCode = 1;
  }
}
