import 'package:get_it/get_it.dart';
import '../utils/database_service.dart';
import '../utils/jwt_service.dart';

final sl = GetIt.instance;

Future<void> setupGlobalDependencies(DatabaseService dbService) async {
  sl.registerSingleton<DatabaseService>(dbService);
  sl.registerLazySingleton<JwtService>(() => JwtService());
}
