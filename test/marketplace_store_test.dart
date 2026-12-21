import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:flutter_test/flutter_test.dart';

/// Règles des diagrammes de séquence 2, 3 et 4, vérifiées sans écran.
void main() {
  late MarketplaceStore store;
  late Vehicule ninebot;
  final demain = DateTime.now().add(const Duration(days: 1));

  /// Prochain dimanche (le magasin Cycles Ennasr est fermé ce jour-là).
  DateTime prochainDimanche() {
    var jour = DateTime.now().add(const Duration(days: 1));
    while (jour.weekday != DateTime.sunday) {
      jour = jour.add(const Duration(days: 1));
    }
    return jour;
  }

  Reservation reserver(Creneau creneau, {DateTime? jour}) =>
      store.demanderReservation(
        vehicule: ninebot,
        jour: jour ?? demain,
        creneau: creneau,
        clientNom: 'Salma B.',
        clientTelephone: '+21698123456',
      );

  setUp(() {
    store = MarketplaceStore();
    ninebot = store.vehicule('demo-3')!;
  });

  group('Modèle', () {
    test('les quatre véhicules de démo suivent le diagramme de classes', () {
      expect(store.vehicules, hasLength(4));
      final velo = store.vehicule('demo-2')!;
      expect(velo.type, TypeVehicule.velo);
      expect(velo.loueur.estMagasin, isTrue);
      expect(ninebot.loueur.type, TypeLoueur.particulier);
    });

    test('la journée chevauche le matin et l’après-midi', () {
      expect(Creneau.journee.chevauche(Creneau.matin), isTrue);
      expect(Creneau.matin.chevauche(Creneau.apresMidi), isFalse);
    });
  });

  group('Séquence 2 : demande de réservation', () {
    test('une demande bloque le créneau (cas A1)', () {
      final r = reserver(Creneau.journee);
      expect(r.statut, StatutReservation.enAttente);
      expect(r.totalEspeces, ninebot.prixJournee + ninebot.caution);
      expect(store.creneauLibre(ninebot, demain, Creneau.matin), isFalse);
      expect(
        () => reserver(Creneau.apresMidi),
        throwsA(isA<ErreurMetier>()),
      );
    });

    test('le matin et l’après-midi peuvent être loués séparément', () {
      reserver(Creneau.matin);
      expect(store.creneauLibre(ninebot, demain, Creneau.apresMidi), isTrue);
      reserver(Creneau.apresMidi);
      expect(store.reservations, hasLength(2));
    });

    test('un jour fermé par le loueur n’est pas réservable', () {
      final magasin = store.vehicule('demo-2')!;
      expect(
        store.creneauLibre(magasin, prochainDimanche(), Creneau.matin),
        isFalse,
      );
    });

    test('le loueur reçoit un message', () {
      reserver(Creneau.journee);
      expect(store.messages.first.destinataire, 'loueur');
    });
  });

  group('Séquence 3 : réponse du loueur', () {
    test('accepter révèle l’adresse exacte au client', () {
      final r = reserver(Creneau.journee);
      expect(r.adresseVisible, isFalse);
      store.accepter(r.id);
      expect(r.statut, StatutReservation.acceptee);
      expect(r.adresseVisible, isTrue);
      expect(store.messages.first.destinataire, 'client');
      expect(store.messages.first.texte, contains(ninebot.adresseExacte));
    });

    test('refuser exige un motif et libère le créneau', () {
      final r = reserver(Creneau.journee);
      expect(() => store.refuser(r.id, '  '), throwsA(isA<ErreurMetier>()));
      store.refuser(r.id, 'En réparation');
      expect(r.statut, StatutReservation.refusee);
      expect(r.motifRefus, 'En réparation');
      expect(store.creneauLibre(ninebot, demain, Creneau.journee), isTrue);
    });

    test('le client peut annuler (cas A3)', () {
      final r = reserver(Creneau.journee);
      store.annuler(r.id);
      expect(r.statut, StatutReservation.annulee);
      expect(store.creneauLibre(ninebot, demain, Creneau.journee), isTrue);
    });

    test('le loueur clôture une location en cours', () {
      final r = reserver(Creneau.journee);
      expect(() => store.cloturer(r.id), throwsA(isA<ErreurMetier>()),
          reason: 'rien à clôturer avant la remise');
      store.accepter(r.id);
      store.enregistrerRemise(
        r.id,
        EtatDesLieux(
          photos: 4,
          cinVerifiee: true,
          especesRecues: true,
          date: DateTime.now(),
        ),
      );
      store.signerContrat(r.id);
      store.cloturer(r.id);
      expect(r.statut, StatutReservation.terminee);
      expect(r.contrat, isNotNull, reason: 'le contrat reste consultable');
      expect(store.creneauLibre(ninebot, demain, Creneau.journee), isTrue);
    });
  });

  group('Séquence 4 : remise, contrat et retour', () {
    test('le parcours complet aboutit à une location terminée', () {
      final r = reserver(Creneau.journee);
      expect(
        () => store.signerContrat(r.id),
        throwsA(isA<ErreurMetier>()),
        reason: 'pas de contrat avant acceptation',
      );
      store.accepter(r.id);

      EtatDesLieux etat({int photos = 4, bool cin = true}) => EtatDesLieux(
        photos: photos,
        cinVerifiee: cin,
        especesRecues: true,
        date: DateTime.now(),
      );
      expect(
        () => store.enregistrerRemise(r.id, etat(photos: 3)),
        throwsA(isA<ErreurMetier>()),
      );
      expect(
        () => store.enregistrerRemise(r.id, etat(cin: false)),
        throwsA(isA<ErreurMetier>()),
      );
      store.enregistrerRemise(r.id, etat());

      final contrat = store.signerContrat(r.id);
      expect(r.statut, StatutReservation.enCours);
      expect(contrat.numero, r.numero);

      store.terminer(r.id, note: 5);
      expect(r.statut, StatutReservation.terminee);
      expect(r.note, 5);
      expect(store.creneauLibre(ninebot, demain, Creneau.journee), isTrue);
    });
  });

  group('Espace loueur : publier une annonce', () {
    test('les prix incohérents sont refusés', () {
      expect(
        () => store.publier(
          nom: 'Vélo test',
          type: TypeVehicule.velo,
          prixDemiJournee: 20,
          prixJournee: 10,
          caution: 100,
          quartier: 'Ariana',
          adresseExacte: '3 rue de Rome, Ariana',
          joursDisponibles: {1},
        ),
        throwsA(isA<ErreurMetier>()),
      );
    });

    test('une annonce valide est ajoutée', () {
      final v = store.publier(
        nom: 'Vélo test',
        type: TypeVehicule.velo,
        prixDemiJournee: 10,
        prixJournee: 18,
        caution: 100,
        quartier: 'Ariana',
        adresseExacte: '3 rue de Rome, Ariana',
        latitude: 36.86,
        longitude: 10.19,
        joursDisponibles: {1, 2, 3},
      );
      expect(store.vehicule(v.id), isNotNull);
      expect(store.vehicules, hasLength(5));
      expect(v.adresseExacte, '3 rue de Rome, Ariana');
      expect(v.latitude, 36.86);
      expect(store.annoncesVisibles.map((x) => x.id), contains(v.id));
    });

    test('une annonce sans adresse exacte est refusée', () {
      expect(
        () => store.publier(
          nom: 'Vélo test',
          type: TypeVehicule.velo,
          prixDemiJournee: 10,
          prixJournee: 18,
          caution: 100,
          quartier: 'Ariana',
          joursDisponibles: {1},
        ),
        throwsA(isA<ErreurMetier>()),
      );
    });

    test('le loueur retire son annonce', () async {
      store.monUid = 'uid-karim';
      final v = store.publier(
        nom: 'Vélo test',
        type: TypeVehicule.velo,
        prixDemiJournee: 10,
        prixJournee: 18,
        caution: 100,
        quartier: 'Ariana',
        adresseExacte: '3 rue de Rome, Ariana',
        joursDisponibles: {1},
        loueur: const Loueur(
          id: 'uid-karim',
          nom: 'Karim',
          type: TypeLoueur.particulier,
        ),
      );
      await store.retirerAnnonce(v.id);
      expect(store.annoncesVisibles.map((x) => x.id), isNot(contains(v.id)));
    });
  });

  group('Synchronisation entre téléphones (Firestore)', () {
    test('une réservation reçue d’un autre téléphone est reconstruite', () {
      final r = reserver(Creneau.matin);
      final document = MarketplaceStore.reservationVersMap(r);

      final autreTelephone = MarketplaceStore();
      autreTelephone.fusionnerReservationDistante(r.id, document);
      final copie = autreTelephone.reservation(r.id)!;
      expect(copie.creneau, Creneau.matin);
      expect(copie.statut, StatutReservation.enAttente);
      expect(autreTelephone.messages.first.destinataire, 'loueur');
    });

    test('l’acceptation distante prévient le client', () {
      final r = reserver(Creneau.journee);
      final document = MarketplaceStore.reservationVersMap(r)
        ..['statut'] = 'acceptee';
      store.fusionnerReservationDistante(r.id, document);
      expect(r.statut, StatutReservation.acceptee);
      expect(store.messages.first.titre, contains('a accepté'));
    });

    test('un créneau verrouillé ailleurs n’est plus libre', () {
      expect(store.creneauLibre(ninebot, demain, Creneau.matin), isTrue);
      store.fusionnerVerrous({
        MarketplaceStore.cleVerrou(ninebot.id, demain, 'matin'): 'res-autre',
      });
      expect(store.creneauLibre(ninebot, demain, Creneau.matin), isFalse);
      expect(store.creneauLibre(ninebot, demain, Creneau.journee), isFalse);
      expect(store.creneauLibre(ninebot, demain, Creneau.apresMidi), isTrue);
    });
  });

  test('on ne peut pas réserver sa propre annonce', () {
    store.monUid = 'uid-karim';
    final annonce = store.publier(
      nom: 'Ma trottinette',
      type: TypeVehicule.trottinette,
      prixDemiJournee: 10,
      prixJournee: 18,
      caution: 100,
      quartier: 'Ariana',
      adresseExacte: '3 rue de Rome, Ariana',
      joursDisponibles: {1, 2, 3, 4, 5, 6, 7},
      loueur: const Loueur(
        id: 'uid-karim',
        nom: 'Karim',
        type: TypeLoueur.particulier,
      ),
    );
    expect(store.estMonAnnonce(annonce), isTrue);
    expect(
      () => store.demanderReservation(
        vehicule: annonce,
        jour: demain,
        creneau: Creneau.matin,
        clientNom: 'Karim',
        clientTelephone: '',
      ),
      throwsA(isA<ErreurMetier>()),
    );
  });

  group('Enregistrement en ligne', () {
    test('une demande refusée par le serveur n’est pas gardée', () async {
      store.persistance = _PersistanceEnPanne();
      await expectLater(
        store.demanderReservationEnLigne(
          vehicule: ninebot,
          jour: demain,
          creneau: Creneau.matin,
          clientNom: 'Salma',
          clientTelephone: '',
        ),
        throwsA(isA<ErreurMetier>()),
      );
      expect(store.reservations, isEmpty);
      expect(store.creneauLibre(ninebot, demain, Creneau.matin), isTrue);
    });

    test('une acceptation non enregistrée revient en attente', () async {
      final r = reserver(Creneau.matin);
      store.persistance = _PersistanceEnPanne();
      final messagesAvant = store.messages.length;
      await expectLater(
        store.accepterEnLigne(r.id),
        throwsA(isA<ErreurMetier>()),
      );
      expect(r.statut, StatutReservation.enAttente);
      expect(store.messages, hasLength(messagesAvant));
    });

    test('une acceptation enregistrée reste acceptée', () async {
      final r = reserver(Creneau.matin);
      store.persistance = _PersistanceOk();
      await store.accepterEnLigne(r.id);
      expect(r.statut, StatutReservation.acceptee);
    });
  });

  test('un problème signalé prévient le loueur', () async {
    final r = reserver(Creneau.matin);
    store.accepter(r.id);
    await store.signalerProbleme(r.id, type: 'Crevaison', description: '');
    expect(store.messages.first.titre, contains('Crevaison'));
    expect(store.nonLus, greaterThan(0));
    store.marquerMessagesLus();
    expect(store.nonLus, 0);
  });

  test('un créneau déjà commencé ne se réserve plus', () {
    final ajd = DateTime.now();
    final aujourdHui = DateTime(ajd.year, ajd.month, ajd.day);
    store.horloge = () => aujourdHui.add(const Duration(hours: 15));
    final ouvert = store.publier(
      nom: 'Vélo test',
      type: TypeVehicule.velo,
      prixDemiJournee: 10,
      prixJournee: 18,
      caution: 100,
      quartier: 'Ariana',
      adresseExacte: '3 rue de Rome',
      joursDisponibles: {1, 2, 3, 4, 5, 6, 7},
    );
    expect(store.creneauLibre(ouvert, aujourdHui, Creneau.matin), isFalse);
    expect(store.creneauLibre(ouvert, aujourdHui, Creneau.apresMidi), isFalse);
    expect(store.creneauLibre(ouvert, aujourdHui, Creneau.journee), isFalse);
    expect(
      () => store.demanderReservation(
        vehicule: ouvert,
        jour: aujourdHui,
        creneau: Creneau.apresMidi,
        clientNom: 'Salma',
        clientTelephone: '',
      ),
      throwsA(isA<ErreurMetier>()),
    );
    // À 11 h, l'après-midi du jour reste réservable.
    store.horloge = () => aujourdHui.add(const Duration(hours: 11));
    expect(store.creneauLibre(ouvert, aujourdHui, Creneau.apresMidi), isTrue);
    expect(store.creneauLibre(ouvert, aujourdHui, Creneau.matin), isFalse);
  });

  test('après déconnexion, plus rien de l’ancien compte', () {
    reserver(Creneau.matin);
    store.reinitialiser();
    expect(store.reservations, isEmpty);
    expect(store.messages, isEmpty);
  });
}

class _PersistanceEnPanne implements PersistanceMarketplace {
  @override
  Future<void> creerReservation(Reservation r) =>
      Future.error(Exception('permission-denied'));
  @override
  Future<void> mettreAJourReservation(Reservation r) =>
      Future.error(Exception('unavailable'));
  @override
  Future<void> publierVehicule(Vehicule v) => Future.error(Exception('x'));
  @override
  Future<void> retirerVehicule(Vehicule v) => Future.error(Exception('x'));
  @override
  Future<void> signaler(Reservation r, Map<String, dynamic> d) =>
      Future.error(Exception('x'));
}

class _PersistanceOk implements PersistanceMarketplace {
  @override
  Future<void> creerReservation(Reservation r) async {}
  @override
  Future<void> mettreAJourReservation(Reservation r) async {}
  @override
  Future<void> publierVehicule(Vehicule v) async {}
  @override
  Future<void> retirerVehicule(Vehicule v) async {}
  @override
  Future<void> signaler(Reservation r, Map<String, dynamic> d) async {}
}
