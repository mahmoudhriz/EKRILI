// lib/core/di/service_locator.dart
import 'package:ekrili/core/di/service_locator/service_locator.config.dart';
import 'package:ekrili/features/auth/data/sources/auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async {
  // Fichier de réglages : assets/config/app.env (un nom sans point au début,
  // pour qu'il soit bien servi aussi sur le web, par exemple sur Render).
  await dotenv.load(fileName: "assets/config/app.env");

  getIt.init();
  assert(getIt.isRegistered<http.Client>(instanceName: 'httpClient'));
  assert(getIt.isRegistered<AuthApiService>(instanceName: 'authApiService'));

  await _initializeAsyncDependencies();
}

Future<void> _initializeAsyncDependencies() async {}
