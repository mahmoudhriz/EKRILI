import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:flutter/foundation.dart';

/// Enregistre annonces et réservations dans Cloud Firestore et écoute les
/// changements faits sur les autres téléphones.
///
/// Collections (voir firebase/firestore.rules) :
/// - `vehicules/{id}` : annonces publiées depuis l'application ;
/// - `reservations/{id}` : demandes, statut, état des lieux, contrat, note ;
/// - `creneaux/{vehicule_date_demi}` : un document par demi-journée prise.
///   Firestore refuse de créer deux fois le même document : deux clients ne
///   peuvent donc pas réserver le même créneau, même au même instant.
class PersistanceFirestore implements PersistanceMarketplace {
  PersistanceFirestore(this.uid, {FirebaseFirestore? base})
    : _db = base ?? FirebaseFirestore.instance;

  final String uid;
  final FirebaseFirestore _db;
  final List<StreamSubscription<Object?>> _abonnements = [];

  CollectionReference<Map<String, dynamic>> get _reservations =>
      _db.collection('reservations');
  CollectionReference<Map<String, dynamic>> get _creneaux =>
      _db.collection('creneaux');
  CollectionReference<Map<String, dynamic>> get _vehicules =>
      _db.collection('vehicules');

  void brancher(MarketplaceStore store) {
    store
      ..monUid = uid
      ..persistance = this;

    void erreur(Object e) => debugPrint('Écoute Firestore interrompue : $e');

    _abonnements.add(
      _vehicules
          .where('actif', isEqualTo: true)
          .snapshots()
          .listen((snap) {
            for (final changement in snap.docChanges) {
              final doc = changement.doc;
              if (changement.type == DocumentChangeType.removed) {
                // L'annonce n'est plus active (retirée par son loueur).
                store.marquerRetiree(doc.id);
              } else {
                store.fusionnerVehiculeDistant(doc.id, doc.data() ?? const {});
              }
            }
          }, onError: erreur),
    );

    _abonnements.add(
      _creneaux.snapshots().listen((snap) {
        store.fusionnerVerrous({
          for (final doc in snap.docs)
            doc.id: '${doc.data()['reservationId'] ?? ''}',
        });
      }, onError: erreur),
    );

    void fusionner(QuerySnapshot<Map<String, dynamic>> snap) {
      for (final doc in snap.docs) {
        store.fusionnerReservationDistante(doc.id, doc.data());
      }
    }

    // Mes demandes en tant que client…
    _abonnements.add(
      _reservations
          .where('clientId', isEqualTo: uid)
          .snapshots()
          .listen(fusionner, onError: erreur),
    );
    // … et celles reçues pour mes annonces (ou les annonces de démo).
    _abonnements.add(
      _reservations
          .where('loueurId', whereIn: [uid, ...MarketplaceStore.loueursDemo])
          .snapshots()
          .listen(fusionner, onError: erreur),
    );
  }

  Map<String, dynamic> _verrou(Reservation r) => {
    'reservationId': r.id,
    'clientId': r.clientId,
    'loueurId': r.vehicule.loueur.id,
  };

  List<DocumentReference<Map<String, dynamic>>> _verrous(Reservation r) => [
    for (final demi in MarketplaceStore.demiJournees(r.creneau))
      _creneaux.doc(MarketplaceStore.cleVerrou(r.vehicule.id, r.jour, demi)),
  ];

  @override
  Future<void> creerReservation(Reservation r) async {
    final lot = _db.batch();
    lot.set(_reservations.doc(r.id), MarketplaceStore.reservationVersMap(r));
    for (final verrou in _verrous(r)) {
      lot.set(verrou, _verrou(r));
    }
    try {
      await lot.commit();
    } on FirebaseException catch (e) {
      debugPrint('Demande ${r.id} refusée par Firestore : ${e.code} ${e.message}');
      if (e.code == 'permission-denied') {
        // Refus des règles : soit le créneau est déjà verrouillé par une
        // autre demande, soit la demande elle-même est invalide. On vérifie
        // pour afficher le bon message.
        if (await _unVerrouExiste(r)) {
          throw const ErreurMetier(
            'Ce créneau vient d’être réservé. Choisissez-en un autre.',
          );
        }
        throw const ErreurMetier(
          'Demande refusée par le serveur. Reconnectez-vous puis réessayez.',
        );
      }
      rethrow;
    }
  }

  Future<bool> _unVerrouExiste(Reservation r) async {
    try {
      for (final verrou in _verrous(r)) {
        if ((await verrou.get()).exists) return true;
      }
    } catch (_) {
      // Lecture impossible : on ne peut pas conclure.
    }
    return false;
  }

  @override
  Future<void> signaler(Reservation r, Map<String, dynamic> donnees) =>
      _db.collection('signalements').add(donnees);

  @override
  Future<void> retirerVehicule(Vehicule v) =>
      _vehicules.doc(v.id).set({'actif': false}, SetOptions(merge: true));

  @override
  Future<void> mettreAJourReservation(Reservation r) async {
    await _reservations.doc(r.id).set(
      MarketplaceStore.reservationVersMap(r),
      SetOptions(merge: true),
    );
    if (!r.statut.bloqueLeCreneau) {
      final lot = _db.batch();
      for (final verrou in _verrous(r)) {
        lot.delete(verrou);
      }
      await lot.commit();
    }
  }

  @override
  Future<void> publierVehicule(Vehicule v) =>
      _vehicules.doc(v.id).set(MarketplaceStore.vehiculeVersMap(v));

  Future<void> debrancher() async {
    for (final a in _abonnements) {
      await a.cancel();
    }
    _abonnements.clear();
  }
}
