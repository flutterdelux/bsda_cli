import 'package:get_it/get_it.dart';
import '../databases/database_client.dart';
import '../utils/jwt_service.dart';

final sl = GetIt.instance;

Future<void> setupGlobalDependencies(DatabaseClient dbClient) async {
  sl.registerSingleton<DatabaseClient>(dbClient);
  sl.registerLazySingleton<JwtService>(() => JwtService());
}
