import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ekrili/core/firebase/demarrage_firebase.dart';
import 'package:ekrili/features/auth/domain/entities/create_user_request.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Comptes utilisateurs enregistrés dans Firestore (classe Utilisateur).
///
/// - `utilisateurs/{uid}` : nom, téléphone, email, note (lisible par tous
///   les comptes connectés) ;
/// - `utilisateurs/{uid}/prive/identite` : CIN, date de naissance, genre
///   (lisible seulement par son propriétaire) ;
/// - `cins/{cin}` : un document par CIN. Firestore refuse de le créer deux
///   fois : c'est `chercherUtilisateur(CIN)` de la séquence 1 corrigée.
///
/// Sans Firebase (web, pas de réseau), toutes les méthodes répondent
/// « inactif » et l'application garde le comportement du mode démo.
abstract final class ComptesFirestore {
  static bool get actif =>
      Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static Future<bool> cinDejaInscrite(String cin) async {
    final doc = await _db.collection('cins').doc(cin.trim()).get();
    return doc.exists;
  }

  static Future<bool> telephoneInscrit(String telephone) async =>
      (await _profilParTelephone(telephone)) != null;

  /// Crée le compte : réserve la CIN, puis enregistre le profil.
  static Future<void> creerCompte(CreateUserRequest demande) async {
    var uid = FirebaseAuth.instance.currentUser!.uid;
    // Ce téléphone porte déjà un autre compte : nouvelle identité Firebase,
    // pour ne pas mélanger les réservations des deux personnes.
    final existant = await _db.collection('utilisateurs').doc(uid).get();
    if (existant.exists &&
        existant.data()?['telephone'] != demande.phoneNumber) {
      uid = await nouvelleIdentiteFirebase() ?? uid;
    }

    final lot = _db.batch();
    lot.set(_db.collection('cins').doc(demande.cin.trim()), {'uid': uid});
    final profil = _db.collection('utilisateurs').doc(uid);
    if (!existant.exists || uid != existant.id) {
      lot.set(profil, {
        'nom': '${demande.firstName.trim()} ${demande.lastName.trim()}'.trim(),
        'telephone': demande.phoneNumber,
        'email': demande.email,
        'noteMoyenne': 0,
        'dateInscription': DateTime.now().toUtc().toIso8601String(),
      });
    }
    lot.set(profil.collection('prive').doc('identite'), {
      'cin': demande.cin.trim(),
      'prenom': demande.firstName.trim(),
      'nomFamille': demande.lastName.trim(),
      'dateNaissance': demande.dateOfBirth.toUtc().toIso8601String(),
      'genre': demande.gender,
    });
    await lot.commit();
  }

  /// Après une connexion par téléphone : le téléphone porte-t-il déjà
  /// l'identité Firebase de ce compte ?
  /// - oui : on recharge ses annonces et réservations ;
  /// - non (compte créé ailleurs, ou autre compte sur ce téléphone) : le
  ///   téléphone prend une identité neuve, pour ne jamais montrer les
  ///   données d'un autre compte. Renvoie `false` dans ce cas.
  static Future<bool> associerAppareil(String uidCompte) async {
    if (uidAppareil == uidCompte) {
      await demarrerFirebase();
      return true;
    }
    await nouvelleIdentiteFirebase();
    return false;
  }

  /// Profil au format de l'API (`data.firstName`, `data.lastName`…), ou
  /// `null` si aucun compte n'a ce numéro.
  static Future<Map<String, dynamic>?> profilApi(
    String telephone,
    Map<String, dynamic> modele,
  ) async {
    final doc = await _profilParTelephone(telephone);
    if (doc == null) return null;
    final d = doc.data();
    final nom = '${d['nom'] ?? ''}'.trim();
    final espace = nom.indexOf(' ');
    final data = Map<String, dynamic>.from(modele['data'] as Map)
      ..['id'] = doc.id
      ..['firstName'] = espace < 0 ? nom : nom.substring(0, espace)
      ..['lastName'] = espace < 0 ? '' : nom.substring(espace + 1)
      ..['email'] = d['email'] ?? ''
      ..['phoneNumber'] = telephone;
    return {'status': 'success', 'data': data};
  }

  static Future<QueryDocumentSnapshot<Map<String, dynamic>>?>
  _profilParTelephone(String telephone) async {
    final requete = await _db
        .collection('utilisateurs')
        .where('telephone', isEqualTo: telephone)
        .limit(1)
        .get();
    return requete.docs.isEmpty ? null : requete.docs.first;
  }
}
