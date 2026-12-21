import 'package:ekrili/core/configs/enviroment/environment_config.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/data/persistance_firestore.dart';
import 'package:ekrili/firebase_options.dart';
import 'package:ekrili/utils/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Où sont enregistrées les annonces et les réservations.
enum EtatFirebase {
  /// Firebase n'est pas prévu sur cette plateforme (web) ou désactivé dans
  /// app.env : l'application tourne en mémoire, c'est voulu.
  desactive,

  /// Connexion en cours.
  connexion,

  /// Données partagées entre téléphones.
  connecte,

  /// Firebase est prévu mais n'a pas répondu : rien n'est partagé.
  horsLigne,
}

/// Firebase est-il prévu sur cette plateforme (Android avec FIREBASE=true) ?
/// Sinon l'application tourne en mémoire, c'est voulu (web, tests).
bool get firebasePrevu =>
    EnvConfig.firebaseActif && DefaultFirebaseOptions.currentPlatform != null;

/// État lu par l'écran d'accueil pour afficher le bandeau « Hors ligne ».
final ValueNotifier<EtatFirebase> etatFirebase =
    ValueNotifier(EtatFirebase.desactive);

/// Connecte l'application au projet Firebase et branche les réservations
/// sur Firestore.
///
/// Si quelque chose échoue (pas de réseau, émulateur lent), l'application
/// démarre quand même, mais l'état passe à [EtatFirebase.horsLigne] : un
/// bandeau le dit à l'utilisateur, et une nouvelle tentative est faite avant
/// chaque demande de réservation (avant : l'application restait en mémoire
/// sans rien dire, et les demandes n'arrivaient jamais au loueur).
Future<bool> demarrerFirebase() async {
  final options = DefaultFirebaseOptions.currentPlatform;
  if (!EnvConfig.firebaseActif || options == null) {
    etatFirebase.value = EtatFirebase.desactive;
    return false;
  }
  MarketplaceStore.instance.reconnecter = demarrerFirebase;
  if (_active != null) return true;
  etatFirebase.value = EtatFirebase.connexion;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: options);
    }
    final auth = FirebaseAuth.instance;
    // Identité Firebase de l'appareil : les règles Firestore exigent un
    // utilisateur connecté. La connexion par SMS reste celle de l'app.
    final utilisateur = auth.currentUser ??
        (await auth.signInAnonymously().timeout(
          const Duration(seconds: 20),
        )).user;
    if (utilisateur == null) {
      etatFirebase.value = EtatFirebase.horsLigne;
      return false;
    }
    _active = PersistanceFirestore(utilisateur.uid)
      ..brancher(MarketplaceStore.instance);
    etatFirebase.value = EtatFirebase.connecte;
    AppLogger.log('Firebase connecté (uid ${utilisateur.uid})');
    return true;
  } catch (erreur) {
    etatFirebase.value = EtatFirebase.horsLigne;
    AppLogger.error('Firebase indisponible, hors ligne', error: erreur);
    return false;
  }
}

PersistanceFirestore? _active;

/// Donne à ce téléphone une nouvelle identité Firebase (nouveau compte créé
/// ou déconnexion). Les données en mémoire de l'ancien compte sont
/// oubliées. Renvoie le nouvel identifiant, ou `null` hors ligne.
Future<String?> nouvelleIdentiteFirebase() async {
  final store = MarketplaceStore.instance;
  await _active?.debrancher();
  _active = null;
  store
    ..persistance = null
    ..monUid = ''
    ..reinitialiser();
  if (Firebase.apps.isEmpty) return null;
  try {
    final auth = FirebaseAuth.instance;
    await auth.signOut();
    final utilisateur = (await auth.signInAnonymously().timeout(
      const Duration(seconds: 20),
    )).user;
    if (utilisateur == null) {
      etatFirebase.value = EtatFirebase.horsLigne;
      return null;
    }
    _active = PersistanceFirestore(utilisateur.uid)..brancher(store);
    etatFirebase.value = EtatFirebase.connecte;
    return utilisateur.uid;
  } catch (erreur) {
    etatFirebase.value = EtatFirebase.horsLigne;
    AppLogger.error('Nouvelle identité Firebase impossible', error: erreur);
    return null;
  }
}

/// Déconnexion : plus aucune donnée de ce compte en mémoire. L'identité
/// Firebase du téléphone est gardée : si la même personne se reconnecte,
/// elle retrouve ses annonces et réservations (voir
/// ComptesFirestore.associerAppareil).
Future<void> deconnexionFirebase() async {
  await _active?.debrancher();
  _active = null;
  MarketplaceStore.instance
    ..persistance = null
    ..monUid = ''
    ..reinitialiser();
}

/// Identifiant Firebase actuel du téléphone (`null` sans Firebase).
String? get uidAppareil =>
    Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid;
