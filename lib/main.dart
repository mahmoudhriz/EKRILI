import 'package:ekrili/common/router/app_router.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/configs/theme/app_theme.dart';
import 'package:ekrili/core/firebase/demarrage_firebase.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/l10n/app_localizations.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. .env + enregistrement des dépendances (GetIt / injectable)
  await configureDependencies();

  // 2. Firebase (Android) : réservations partagées. Sans réseau, l'app
  //    continue en mémoire.
  await demarrerFirebase();

  // 3. Base locale Hive (utilisateur connecté)
  await getIt<StorageService>().initHive();

  // 4. État d'authentification lu depuis le stockage avant d'afficher le routeur
  await AppRouter.authNotifier.initializeAuth();

  FlutterError.onError = (details) {
    AppLogger.error(
      'Flutter error: ${details.exceptionAsString()}',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  runApp(const ProviderScope(child: EkriliApp()));
}

class EkriliApp extends ConsumerWidget {
  const EkriliApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return MaterialApp.router(
      title: 'EKRILI',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.router,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // Les écrans de location sont dessinés en clair et en français :
      // l'application reste en thème clair et en français pour être
      // cohérente partout (le choix a été retiré des paramètres).
      themeMode: ThemeMode.light,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
