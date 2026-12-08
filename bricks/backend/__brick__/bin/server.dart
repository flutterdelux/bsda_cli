import 'dart:io';

import 'package:{{backend_name}}/src/shared/databases/database_migrator.dart';
import 'package:{{backend_name}}/src/shared/di/injection.dart';
import 'package:{{backend_name}}/src/shared/middlewares/error_handler_middleware.dart';
import 'package:{{backend_name}}/src/shared/middlewares/request_logger_middleware.dart';
import 'package:{{backend_name}}/src/shared/utils/app_logger.dart';
import 'package:{{backend_name}}/src/shared/databases/database_client.dart';
import 'package:{{backend_name}}/src/shared/utils/env_helper.dart';
import 'package:{{backend_name}}/src/v1/v1.dart';
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_router/shelf_router.dart';

void main(List<String> args) async {
  AppLogger.init();
  final log = Logger('Server');

  // 1. Initialize PostgreSQL Connection Pool
  final dbClient = DatabaseClient();
  await dbClient.initialize();
  log.info('Connected to PostgreSQL pool successfully!');

  // 2. Run database migrations automatically on startup
  await DatabaseMigrator(dbClient.pool).migrate();

  // 3. Setup Global Dependencies (GetIt)
  await setupGlobalDependencies(dbClient);
  registerV1Dependencies();
  log.info('Dependencies registered successfully!');

  // 4. Setup Root Router & API Versioning
  final rootRouter = Router();
  rootRouter.get('/health', (Request request) => Response.ok('OK'));
  rootRouter.mount('/api/v1', V1Router().router.call);

  // 5. Setup Middleware Pipeline & HTTP Server
  final handler = const Pipeline()
      .addMiddleware(requestLoggerMiddleware())
      .addMiddleware(corsHeaders())
      .addMiddleware(errorHandlerMiddleware())
      .addHandler(rootRouter.call);

  final server = await io.serve(handler, EnvHelper.host, EnvHelper.port);
  log.info('Listening on http://${server.address.host}:${server.port}');

  // 6. Graceful Shutdown
  Future<void> shutdown() async {
    log.info('Shutdown signal received. Stopping server...');
    await server.close(force: true);
    log.info('HTTP server closed.');

    await sl.reset();
    log.info('Service locator reset.');

    await dbClient.pool.close();
    log.info('PostgreSQL connection pool closed.');

    log.info('Application terminated gracefully.');
    exit(0);
  }

  ProcessSignal.sigint.watch().listen((_) => shutdown());
  if (Platform.isLinux || Platform.isMacOS) {
    ProcessSignal.sigterm.watch().listen((_) => shutdown());
  }
}
