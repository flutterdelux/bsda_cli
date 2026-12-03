import 'dart:io';

import 'package:{{backend_name}}/src/shared/databases/database_migrator.dart';
import 'package:{{backend_name}}/src/shared/di/injection.dart';
import 'package:{{backend_name}}/src/shared/middlewares/error_handler_middleware.dart';
import 'package:{{backend_name}}/src/shared/utils/database_service.dart';
import 'package:{{backend_name}}/src/shared/utils/env_helper.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_router/shelf_router.dart';

void main(List<String> args) async {
  // 1. Initialize PostgreSQL Connection Pool
  final dbService = DatabaseService();
  await dbService.initialize();
  print('[Database] Connected to PostgreSQL pool successfully!');

  // 2. Run database migrations automatically on startup
  await DatabaseMigrator(dbService.pool).migrate();

  // 3. Setup Global Dependencies (GetIt)
  await setupGlobalDependencies(dbService);
  print('[DI] Global dependencies registered successfully!');

  // 4. Setup Root Router & API Versioning
  final rootRouter = Router();
  rootRouter.get('/health', (Request request) => Response.ok('OK'));

  // 5. Setup Middleware Pipeline & HTTP Server
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsHeaders())
      .addMiddleware(errorHandlerMiddleware())
      .addHandler(rootRouter.call);

  final server = await io.serve(
    handler,
    InternetAddress.anyIPv4,
    EnvHelper.port,
  );
  print('[Server] Listening on http://${server.address.host}:${server.port}');

  // 6. Graceful Shutdown
  Future<void> shutdown() async {
    print('\n[Server] Shutdown signal received. Stopping server...');
    await server.close(force: true);
    print('[Server] HTTP server closed.');

    await sl.reset();
    print('[DI] Service locator reset.');

    await dbService.pool.close();
    print('[Database] PostgreSQL connection pool closed.');

    print('[Server] Application terminated gracefully.');
    exit(0);
  }

  ProcessSignal.sigint.watch().listen((_) => shutdown());
  if (Platform.isLinux || Platform.isMacOS) {
    ProcessSignal.sigterm.watch().listen((_) => shutdown());
  }
}
