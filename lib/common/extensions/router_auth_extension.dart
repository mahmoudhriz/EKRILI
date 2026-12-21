import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ekrili/common/router/app_router.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/firebase/demarrage_firebase.dart';
import 'package:ekrili/features/profile/presentation/provider/user_provider.dart';

extension RouterExtension on BuildContext {
  void authenticateAndRedirect() async {
    // Le profil affiché est celui du compte qui vient de se connecter.
    ProviderScope.containerOf(this, listen: false).invalidate(userProvider);
    AppRouter.getAuthNotifier.setAuthenticated(true);
    go(AppPaths.home);
  }

  void logout() async {
    final conteneur = ProviderScope.containerOf(this, listen: false);
    AppRouter.getAuthNotifier.setAuthenticated(false);
    final storageService = getIt<StorageService>();
    await storageService.deleteUser();
    // Avant : les réservations et annonces du compte restaient en mémoire
    // et le compte suivant les voyait.
    await deconnexionFirebase();
    conteneur.invalidate(userProvider);
    if (mounted) go(AppPaths.auth);
  }
}
