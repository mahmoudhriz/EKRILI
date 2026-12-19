import 'package:ekrili/core/configs/enviroment/environment_config.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/data/persistance_firestore.dart';
import 'package:ekrili/firebase_options.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Connecte l'application au projet Firebase et branche les réservations
/// sur Firestore.
///
/// Si quelque chose échoue (pas de réseau, plateforme non configurée),
/// l'application continue en mémoire, comme en mode démo : elle ne doit
/// jamais rester bloquée au démarrage.
Future<bool> demarrerFirebase() async {
  final options = DefaultFirebaseOptions.currentPlatform;
  if (!EnvConfig.firebaseActif || options == null) return false;
  try {
    await Firebase.initializeApp(options: options);
    final auth = FirebaseAuth.instance;
    // Identité Firebase de l'appareil : les règles Firestore exigent un
    // utilisateur connecté. La connexion par SMS reste celle de l'app.
    final utilisateur = auth.currentUser ??
        (await auth.signInAnonymously().timeout(
          const Duration(seconds: 10),
        )).user;
    if (utilisateur == null) return false;
    _active = PersistanceFirestore(utilisateur.uid)
      ..brancher(MarketplaceStore.instance);
    AppLogger.log('Firebase connecté (uid ${utilisateur.uid})');
    return true;
  } catch (erreur) {
    AppLogger.error('Firebase indisponible, mode local', error: erreur);
    return false;
  }
}

PersistanceFirestore? _active;

/// Donne à ce téléphone une nouvelle identité Firebase (nouveau compte créé
/// sur un appareil qui en portait déjà un). Les réservations en mémoire de
/// l'ancien compte sont oubliées. Renvoie le nouvel identifiant.
Future<String?> nouvelleIdentiteFirebase() async {
  final auth = FirebaseAuth.instance;
  await _active?.debrancher();
  final store = MarketplaceStore.instance
    ..persistance = null
    ..monUid = ''
    ..reinitialiser();
  await auth.signOut();
  final utilisateur = (await auth.signInAnonymously()).user;
  if (utilisateur == null) return null;
  _active = PersistanceFirestore(utilisateur.uid)..brancher(store);
  return utilisateur.uid;
}
