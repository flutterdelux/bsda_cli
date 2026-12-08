import 'package:postgres/postgres.dart';

import '../utils/env_helper.dart';

class DatabaseClient {
  late Pool _pool;
  late Endpoint _endpoint;

  Future<void> initialize() async {
    _endpoint = Endpoint(
      host: EnvHelper.dbHost,
      port: EnvHelper.dbPort,
      database: EnvHelper.dbName,
      username: EnvHelper.dbUsername,
      password: EnvHelper.dbPassword,
    );

    _pool = Pool.withEndpoints(
      [_endpoint],
      settings: const PoolSettings(
        maxConnectionCount: 10,
        sslMode: SslMode.disable,
      ),
    );
  }

  Pool get pool => _pool;

  // New function to obtain a single connection (not a pool) for LISTEN/NOTIFY
  Future<Connection> getDedicatedConnection() async {
    return await Connection.open(
      _endpoint,
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );
  }
}
