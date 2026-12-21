import 'dart:async';

import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/marketplace/domain/tarifs_demo.dart';
import 'package:flutter/foundation.dart';

/// Annonces, réservations et messages de l'application.
///
/// En mode démo tout reste en mémoire, sur le téléphone. Avec Firebase, les
/// mêmes opérations écrivent dans les collections `vehicules`,
/// `reservations` et `messages` (voir firebase/firestore.rules).
///
/// Les écrans écoutent ce store avec `ListenableBuilder` : quand une demande
/// est acceptée côté loueur, l'écran du client se met à jour tout seul.
/// Là où les réservations sont enregistrées en dehors du téléphone
/// (Firestore). `null` en mode local et dans les tests.
abstract class PersistanceMarketplace {
  /// Écrit la nouvelle demande et pose ses verrous de créneau.
  /// Lève [ErreurMetier] si le créneau vient d'être pris ailleurs.
  Future<void> creerReservation(Reservation reservation);

  /// Enregistre un changement de statut, d'état des lieux, de contrat ou de
  /// note, et libère les créneaux quand la réservation se termine.
  Future<void> mettreAJourReservation(Reservation reservation);

  Future<void> publierVehicule(Vehicule vehicule);

  /// Passe l'annonce à `actif = false` (les règles interdisent la
  /// suppression).
  Future<void> retirerVehicule(Vehicule vehicule);

  /// Enregistre un problème signalé pendant une location.
  Future<void> signaler(Reservation reservation, Map<String, dynamic> donnees);
}

class MarketplaceStore extends ChangeNotifier {
  /// Instance utilisée par l'application.
  static final MarketplaceStore instance = MarketplaceStore();

  MarketplaceStore() {
    _vehicules.addAll(_vehiculesDemo());
  }

  /// Position d'une annonce quand le GPS du loueur n'est pas disponible
  /// (centre de Tunis, Les Berges du Lac).
  static const positionParDefaut = (36.8380, 10.2400);

  /// Annonces visibles par les clients : véhicules de démonstration et
  /// annonces publiées, actives.
  List<Vehicule> get annoncesVisibles =>
      _vehicules.where((v) => !_annoncesRetirees.contains(v.id)).toList();

  /// Annonces retirées par leur loueur (ici ou sur un autre téléphone).
  final Set<String> _annoncesRetirees = {};

  bool estRetiree(Vehicule v) => _annoncesRetirees.contains(v.id);

  /// Une annonce a disparu des annonces actives de Firestore.
  void marquerRetiree(String id) {
    if (_annoncesRetirees.add(id)) notifyListeners();
  }

  /// Le loueur retire son annonce : elle disparaît de la carte et de la
  /// liste (les réservations déjà acceptées restent valables).
  Future<void> retirerAnnonce(String id) async {
    final v = vehicule(id);
    if (v == null || !estMonAnnonce(v)) {
      throw const ErreurMetier('Vous ne pouvez retirer que vos annonces.');
    }
    _annoncesRetirees.add(v.id);
    notifyListeners();
    final p = persistance;
    if (p == null) return;
    try {
      await p.retirerVehicule(v).timeout(delaiEnvoi);
    } catch (erreur) {
      _annoncesRetirees.remove(v.id);
      notifyListeners();
      throw ErreurMetier(messageErreurEnvoi(erreur));
    }
  }

  /// Branché par PersistanceFirestore quand Firebase est disponible.
  PersistanceMarketplace? persistance;

  /// Identifiant Firebase de cet appareil (vide en mode local).
  String monUid = '';

  /// Loueurs des véhicules de démonstration : n'importe quel compte peut
  /// jouer leur rôle pendant la démo (même liste que dans les règles).
  static const loueursDemo = ['loueur-karim', 'magasin-cycles-ennasr'];

  /// Ce téléphone peut-il gérer les annonces de ce loueur ?
  bool estMonAnnonce(Vehicule v) => monUid.isNotEmpty && v.loueur.id == monUid;

  bool gereLoueur(Loueur loueur) =>
      monUid.isEmpty || loueur.id == monUid || loueursDemo.contains(loueur.id);

  /// Créneaux déjà pris par d'autres téléphones : clé → id de réservation.
  final Map<String, String> _verrousDistants = {};

  final List<Vehicule> _vehicules = [];
  final List<Reservation> _reservations = [];
  final List<MessageApp> _messages = [];
  int _compteur = 411;

  List<Vehicule> get vehicules => List.unmodifiable(_vehicules);
  List<MessageApp> get messages => List.unmodifiable(_messages.reversed);

  /// Réservations les plus récentes d'abord.
  List<Reservation> get reservations =>
      List.unmodifiable(_reservations.reversed);

  List<Reservation> get demandesEnAttente => reservations
      .where((r) => r.statut == StatutReservation.enAttente)
      .toList();

  Reservation? reservation(String id) {
    for (final r in _reservations) {
      if (r.id == id) return r;
    }
    return null;
  }

  Vehicule? vehicule(String id) {
    for (final v in _vehicules) {
      if (v.id == id) return v;
    }
    return null;
  }

  /// Fiche complète d'un véhicule venu de l'API (ou du mode démo).
  /// Si l'annonce n'existe pas encore ici, on la crée à partir des champs
  /// de l'API pour garder la même logique de réservation.
  Vehicule vehiculePourScooter(Scooter scooter) {
    final connu = vehicule(scooter.id);
    if (connu != null) return connu;
    final estVelo =
        scooter.name.toLowerCase().contains('vélo') ||
        scooter.name.toLowerCase().contains('velo');
    final nouveau = Vehicule(
      id: scooter.id,
      nom: scooter.name,
      type: estVelo ? TypeVehicule.velo : TypeVehicule.trottinette,
      loueur: Loueur(
        id: scooter.createdBy,
        nom: scooter.createdBy.isEmpty ? 'Loueur' : scooter.createdBy,
        type: TypeLoueur.particulier,
      ),
      prixDemiJournee: TarifsDemo.demiJournee,
      prixJournee: TarifsDemo.journee,
      caution: TarifsDemo.caution,
      quartier: scooter.lastStation,
      adresseExacte: scooter.lastStation,
      latitude: scooter.latitude,
      longitude: scooter.longitude,
      batterie: scooter.batteryLevel,
    );
    _vehicules.add(nouveau);
    return nouveau;
  }

  static DateTime _jourSeul(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Heure actuelle (remplaçable dans les tests).
  DateTime Function() horloge = DateTime.now;

  /// Le créneau a-t-il déjà commencé ? On ne réserve pas un créneau
  /// entamé (avant : un après-midi 13 h – 18 h restait réservable à 17 h).
  bool creneauCommence(DateTime jour, Creneau creneau) {
    final maintenant = horloge();
    final debut = DateTime(jour.year, jour.month, jour.day, creneau.heureDebut);
    return !maintenant.isBefore(debut);
  }

  /// Le créneau est-il encore libre ? (cas « Réserver un créneau », A1)
  bool creneauLibre(Vehicule vehicule, DateTime jour, Creneau creneau) {
    if (!vehicule.disponibleLe(jour)) return false;
    if (creneauCommence(jour, creneau)) return false;
    final j = _jourSeul(jour);
    final prisAilleurs = demiJournees(creneau).any((demi) {
      final id = _verrousDistants[cleVerrou(vehicule.id, j, demi)];
      return id != null && reservation(id) == null;
    });
    if (prisAilleurs) return false;
    return !_reservations.any(
      (r) =>
          r.vehicule.id == vehicule.id &&
          _jourSeul(r.jour) == j &&
          r.statut.bloqueLeCreneau &&
          r.creneau.chevauche(creneau),
    );
  }

  /// Jours (0 = aujourd'hui … 6) où le véhicule a au moins une demande ou
  /// une réservation, pour le calendrier de l'espace loueur.
  Map<int, StatutReservation> occupationSemaine(Vehicule vehicule) {
    final aujourdHui = _jourSeul(DateTime.now());
    final resultat = <int, StatutReservation>{};
    for (final r in _reservations) {
      if (r.vehicule.id != vehicule.id || !r.statut.bloqueLeCreneau) continue;
      final ecart = _jourSeul(r.jour).difference(aujourdHui).inDays;
      if (ecart < 0 || ecart > 6) continue;
      final dejaReserve =
          resultat[ecart] == StatutReservation.acceptee ||
          resultat[ecart] == StatutReservation.enCours;
      if (!dejaReserve) resultat[ecart] = r.statut;
    }
    return resultat;
  }

  // ---------------------------------------------------------------------
  // Séquence 2 : le client envoie une demande
  // ---------------------------------------------------------------------

  Reservation demanderReservation({
    required Vehicule vehicule,
    required DateTime jour,
    required Creneau creneau,
    required String clientNom,
    required String clientTelephone,
    String clientId = '',
  }) {
    final aujourdHui = _jourSeul(horloge());
    if (_jourSeul(jour).isBefore(aujourdHui)) {
      throw const ErreurMetier('Choisissez une date à partir d’aujourd’hui.');
    }
    if (creneauCommence(jour, creneau)) {
      throw const ErreurMetier(
        'Ce créneau a déjà commencé. Choisissez un créneau à venir.',
      );
    }
    final client = clientId.isEmpty ? monUid : clientId;
    if (client.isNotEmpty && vehicule.loueur.id == client) {
      throw const ErreurMetier(
        'C’est votre annonce : vous ne pouvez pas la réserver.',
      );
    }
    if (!creneauLibre(vehicule, jour, creneau)) {
      throw const ErreurMetier(
        'Ce créneau vient d’être réservé. Choisissez-en un autre.',
      );
    }
    _compteur++;
    final maintenant = DateTime.now();
    // Identifiant unique même entre plusieurs téléphones.
    final suffixe = (maintenant.microsecondsSinceEpoch % 100000)
        .toString()
        .padLeft(5, '0');
    final reservation = Reservation(
      id: 'res-${maintenant.millisecondsSinceEpoch}-$_compteur',
      numero: 'EK-${maintenant.year}-$suffixe',
      vehicule: vehicule,
      clientId: client,
      clientNom: clientNom,
      clientTelephone: clientTelephone,
      jour: _jourSeul(jour),
      creneau: creneau,
      creeLe: DateTime.now(),
    );
    _reservations.add(reservation);
    _envoyerMessage(
      'loueur',
      'Nouvelle demande',
      '$clientNom souhaite louer ${vehicule.nom} (${creneau.libelle}).',
      reservation,
    );
    notifyListeners();
    return reservation;
  }

  // ---------------------------------------------------------------------
  // Séquence 3 : le loueur accepte ou refuse
  // ---------------------------------------------------------------------

  void accepter(String id) {
    final r = _exiger(id, StatutReservation.enAttente, 'accepter');
    r.statut = StatutReservation.acceptee;
    _envoyerMessage(
      'client',
      '${r.vehicule.loueur.nom} a accepté',
      'Rendez-vous ${r.creneau.horaire} au ${r.vehicule.adresseExacte}. '
          'Apportez ${r.totalEspeces} DT en espèces et votre CIN.',
      r,
    );
    _persister(r);
    notifyListeners();
  }

  void refuser(String id, String motif) {
    final texte = motif.trim();
    if (texte.isEmpty) {
      throw const ErreurMetier('Indiquez le motif du refus au client.');
    }
    final r = _exiger(id, StatutReservation.enAttente, 'refuser');
    r.statut = StatutReservation.refusee;
    r.motifRefus = texte;
    _envoyerMessage(
      'client',
      'Demande refusée',
      '${r.vehicule.loueur.nom} ne peut pas : $texte',
      r,
    );
    _persister(r);
    notifyListeners();
  }

  /// Le client annule (cas A3). Le créneau redevient libre.
  void annuler(String id) {
    final r = reservation(id);
    if (r == null ||
        (r.statut != StatutReservation.enAttente &&
            r.statut != StatutReservation.acceptee)) {
      throw const ErreurMetier('Cette réservation ne peut plus être annulée.');
    }
    r.statut = StatutReservation.annulee;
    _envoyerMessage(
      'loueur',
      'Réservation annulée',
      '${r.clientNom} a annulé ${r.vehicule.nom} (${r.creneau.libelle}).',
      r,
    );
    _persister(r);
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Séquence 4 : remise, contrat, retour
  // ---------------------------------------------------------------------

  void enregistrerRemise(String id, EtatDesLieux etat) {
    final r = _exiger(id, StatutReservation.acceptee, 'remettre');
    if (etat.photos < 4) {
      throw const ErreurMetier('Vérifiez les 4 faces du véhicule.');
    }
    if (!etat.cinVerifiee) {
      throw const ErreurMetier('Comparez la CIN du client à sa carte.');
    }
    if (!etat.especesRecues) {
      throw const ErreurMetier('Confirmez que les espèces sont reçues.');
    }
    r.remise = etat;
    _persister(r);
    notifyListeners();
  }

  /// Signature du contrat : la location commence. Le contrat est enregistré
  /// avec la réservation et reste consultable dans « Mes réservations »
  /// (aucun e-mail n'est envoyé : pas de Cloud Functions sur l'offre Spark).
  Contrat signerContrat(String id) {
    final r = _exiger(id, StatutReservation.acceptee, 'signer');
    if (r.remise == null) {
      throw const ErreurMetier('Faites d’abord l’état des lieux.');
    }
    final contrat = Contrat(
      numero: r.numero,
      signeLe: DateTime.now(),
      envoyeA: const [],
    );
    r.contrat = contrat;
    r.statut = StatutReservation.enCours;
    _envoyerMessage(
      'client',
      'Contrat ${contrat.numero} signé',
      'La location commence. Le contrat est dans « Mes réservations ».',
      r,
    );
    _persister(r);
    notifyListeners();
    return contrat;
  }

  void terminer(String id, {required int note}) {
    final r = _exiger(id, StatutReservation.enCours, 'terminer');
    if (note < 1 || note > 5) {
      throw const ErreurMetier('La note va de 1 à 5 étoiles.');
    }
    r.note = note;
    r.statut = StatutReservation.terminee;
    _envoyerMessage(
      'loueur',
      'Véhicule rendu',
      '${r.clientNom} a rendu ${r.vehicule.nom} et laissé $note/5.',
      r,
    );
    _persister(r);
    notifyListeners();
  }

  /// Le loueur clôture la location : véhicule récupéré, état vérifié,
  /// caution rendue. Le client pourra encore laisser une note dans
  /// « Mes réservations » (la note n'est pas obligatoire pour clôturer).
  void cloturer(String id) {
    final r = _exiger(id, StatutReservation.enCours, 'clôturer');
    r.statut = StatutReservation.terminee;
    _envoyerMessage(
      'client',
      'Location clôturée',
      '${r.vehicule.loueur.nom} a récupéré ${r.vehicule.nom} et vous a rendu '
          'la caution de ${r.caution} DT.',
      r,
    );
    _persister(r);
    notifyListeners();
  }

  Future<void> cloturerEnLigne(String id) => _enLigne(id, () => cloturer(id));

  /// Ce téléphone est-il le client de cette réservation ?
  bool estClientDe(Reservation r) =>
      monUid.isEmpty || r.clientId.isEmpty || r.clientId == monUid;

  // ---------------------------------------------------------------------
  // Espace loueur : publier une annonce
  // ---------------------------------------------------------------------

  Vehicule publier({
    required String nom,
    required TypeVehicule type,
    required int prixDemiJournee,
    required int prixJournee,
    required int caution,
    required String quartier,
    required Set<int> joursDisponibles,
    String adresseExacte = '',
    double? latitude,
    double? longitude,
    Loueur? loueur,
  }) {
    if (adresseExacte.trim().isEmpty) {
      throw const ErreurMetier(
        'Indiquez l’adresse exacte : le client la reçoit après acceptation.',
      );
    }
    if (nom.trim().isEmpty) {
      throw const ErreurMetier('Donnez un nom au véhicule.');
    }
    if (prixDemiJournee <= 0 || prixJournee <= 0 || caution < 0) {
      throw const ErreurMetier('Les prix doivent être positifs.');
    }
    if (prixJournee < prixDemiJournee) {
      throw const ErreurMetier(
        'Le prix de la journée doit être au moins celui de la demi-journée.',
      );
    }
    if (joursDisponibles.isEmpty) {
      throw const ErreurMetier('Ouvrez au moins un jour de disponibilité.');
    }
    final v = Vehicule(
      id: 'annonce-${DateTime.now().millisecondsSinceEpoch}',
      nom: nom.trim(),
      type: type,
      loueur: loueur ?? _karim,
      prixDemiJournee: prixDemiJournee,
      prixJournee: prixJournee,
      caution: caution,
      quartier: quartier,
      adresseExacte: adresseExacte.trim(),
      latitude: latitude ?? positionParDefaut.$1,
      longitude: longitude ?? positionParDefaut.$2,
      joursDisponibles: joursDisponibles,
    );
    _vehicules.add(v);
    notifyListeners();
    return v;
  }

  /// Enregistre en ligne une annonce créée par [publier]. Si l'envoi échoue,
  /// l'annonce est retirée de ce téléphone et l'erreur remonte : le loueur
  /// ne croit pas avoir publié une annonce que personne ne voit.
  Future<void> envoyerAnnonce(Vehicule v) async {
    if (persistance == null && reconnecter != null) {
      await reconnecter!().timeout(delaiEnvoi, onTimeout: () => false);
    }
    final p = persistance;
    if (p == null) {
      if (reconnecter == null) return; // mode local voulu (web, tests)
      _vehicules.remove(v);
      notifyListeners();
      throw const ErreurMetier(
        'Hors ligne : l’annonce n’a pas pu être publiée. Réessayez.',
      );
    }
    try {
      await p.publierVehicule(v).timeout(delaiEnvoi);
    } catch (erreur) {
      _vehicules.remove(v);
      notifyListeners();
      throw ErreurMetier(messageErreurEnvoi(erreur));
    }
  }

  // ---------------------------------------------------------------------
  // Synchronisation avec Firestore
  // ---------------------------------------------------------------------

  /// Comme [demanderReservation], puis attend l'enregistrement en ligne.
  /// Si un autre téléphone a pris le créneau entre-temps, la demande est
  /// retirée et l'erreur remonte à l'écran.
  Future<Reservation> demanderReservationEnLigne({
    required Vehicule vehicule,
    required DateTime jour,
    required Creneau creneau,
    required String clientNom,
    required String clientTelephone,
  }) async {
    if (persistance == null && reconnecter != null) {
      // Firebase n'a pas répondu au démarrage : on réessaie avant d'envoyer,
      // et on refuse plutôt que de garder la demande sur ce seul téléphone.
      final connecte = await reconnecter!().timeout(
        delaiEnvoi,
        onTimeout: () => false,
      );
      if (!connecte || persistance == null) {
        throw const ErreurMetier(
          'Hors ligne : la demande ne peut pas être envoyée au loueur. '
          'Vérifiez Internet puis réessayez.',
        );
      }
    }
    final r = demanderReservation(
      vehicule: vehicule,
      jour: jour,
      creneau: creneau,
      clientNom: clientNom,
      clientTelephone: clientTelephone,
    );
    final p = persistance;
    if (p == null) return r;
    try {
      await p.creerReservation(r).timeout(delaiEnvoi);
      return r;
    } catch (erreur) {
      _reservations.remove(r);
      _messages.removeWhere((m) => m.reservationId == r.id);
      if (_messagesVus > _messages.length) _messagesVus = _messages.length;
      notifyListeners();
      throw ErreurMetier(messageErreurEnvoi(erreur));
    }
  }

  void _persister(Reservation r) {
    final p = persistance;
    if (p == null) return;
    final envoi = p.mettreAJourReservation(r);
    _dernierEnvoi = envoi;
    // Les écrans attendent l'envoi avec les méthodes « …EnLigne » ; ici on
    // évite seulement une erreur non traitée.
    envoi.catchError(
      (Object e) => debugPrint('Réservation ${r.id} non enregistrée : $e'),
    );
  }

  /// Dernière écriture Firestore lancée par [_persister].
  Future<void>? _dernierEnvoi;

  /// Exécute une action sur une réservation, puis attend son enregistrement
  /// en ligne. Si Firestore refuse ou ne répond pas, la réservation et les
  /// messages reviennent à leur état d'avant et l'erreur remonte à l'écran :
  /// l'utilisateur ne voit jamais un succès qui n'a pas eu lieu.
  Future<T> _enLigne<T>(String id, T Function() action) async {
    final r = reservation(id);
    final avant = r == null ? null : _EtatReservation.de(r);
    final nbMessages = _messages.length;
    _dernierEnvoi = null;
    final resultat = action();
    final envoi = _dernierEnvoi;
    _dernierEnvoi = null;
    if (envoi == null) return resultat;
    try {
      await envoi.timeout(delaiEnvoi);
      return resultat;
    } catch (erreur) {
      if (r != null && avant != null) avant.restaurer(r);
      if (_messages.length > nbMessages) {
        _messages.removeRange(nbMessages, _messages.length);
      }
      if (_messagesVus > _messages.length) _messagesVus = _messages.length;
      notifyListeners();
      throw ErreurMetier(messageErreurEnvoi(erreur));
    }
  }

  /// Délai maximal d'un enregistrement en ligne.
  static const delaiEnvoi = Duration(seconds: 15);

  /// Message lisible pour une écriture qui a échoué.
  static String messageErreurEnvoi(Object erreur) {
    if (erreur is ErreurMetier) return erreur.message;
    if (erreur is TimeoutException) {
      return 'Le serveur ne répond pas. Vérifiez Internet puis réessayez.';
    }
    final texte = '$erreur';
    if (texte.contains('permission-denied')) {
      return 'Action refusée par le serveur. Reconnectez-vous puis réessayez.';
    }
    return 'Connexion impossible. Vérifiez Internet puis réessayez.';
  }

  Future<void> accepterEnLigne(String id) => _enLigne(id, () => accepter(id));

  Future<void> refuserEnLigne(String id, String motif) =>
      _enLigne(id, () => refuser(id, motif));

  Future<void> annulerEnLigne(String id) => _enLigne(id, () => annuler(id));

  Future<void> enregistrerRemiseEnLigne(String id, EtatDesLieux etat) =>
      _enLigne(id, () => enregistrerRemise(id, etat));

  Future<Contrat> signerContratEnLigne(String id) =>
      _enLigne(id, () => signerContrat(id));

  Future<void> terminerEnLigne(String id, {required int note}) =>
      _enLigne(id, () => terminer(id, note: note));

  /// Demi-journées occupées par un créneau (la journée prend les deux).
  static List<String> demiJournees(Creneau creneau) => switch (creneau) {
    Creneau.matin => const ['matin'],
    Creneau.apresMidi => const ['apresMidi'],
    Creneau.journee => const ['matin', 'apresMidi'],
  };

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Identifiant du document `creneaux/{clé}` qui verrouille une
  /// demi-journée : deux demandes sur le même créneau ne peuvent pas créer
  /// le même document (règle Firestore « create » seulement).
  static String cleVerrou(String vehiculeId, DateTime jour, String demi) =>
      '${vehiculeId}_${_date(jour)}_$demi';

  /// Réservation → document Firestore (types simples uniquement).
  static Map<String, dynamic> reservationVersMap(Reservation r) => {
    'vehiculeId': r.vehicule.id,
    'loueurId': r.vehicule.loueur.id,
    'clientId': r.clientId,
    'clientNom': r.clientNom,
    'clientTelephone': r.clientTelephone,
    'numero': r.numero,
    'jour': _date(r.jour),
    'creneau': r.creneau.name,
    'statut': r.statut.name,
    'prix': r.prix,
    'caution': r.caution,
    'creeLe': r.creeLe.toIso8601String(),
    'motifRefus': r.motifRefus,
    'remise': r.remise == null
        ? null
        : {
            'photos': r.remise!.photos,
            'cinVerifiee': r.remise!.cinVerifiee,
            'especesRecues': r.remise!.especesRecues,
            'date': r.remise!.date.toIso8601String(),
          },
    'contrat': r.contrat == null
        ? null
        : {
            'numero': r.contrat!.numero,
            'signeLe': r.contrat!.signeLe.toIso8601String(),
            'envoyeA': r.contrat!.envoyeA,
          },
    'note': r.note,
  };

  static Map<String, dynamic> vehiculeVersMap(Vehicule v) => {
    'nom': v.nom,
    'type': v.type.name,
    'loueurId': v.loueur.id,
    'loueurNom': v.loueur.nom,
    'loueurType': v.loueur.type.name,
    'loueurTelephone': v.loueur.telephone,
    'prixDemiJournee': v.prixDemiJournee,
    'prixJournee': v.prixJournee,
    'caution': v.caution,
    'quartier': v.quartier,
    'adresseExacte': v.adresseExacte,
    'latitude': v.latitude,
    'longitude': v.longitude,
    'joursDisponibles': v.joursDisponibles.toList()..sort(),
    'actif': true,
  };

  static T _enum<T extends Enum>(List<T> valeurs, Object? nom, T defaut) {
    for (final v in valeurs) {
      if (v.name == nom) return v;
    }
    return defaut;
  }

  static DateTime? _dateLue(Object? texte) =>
      texte is String ? DateTime.tryParse(texte) : null;

  /// Annonce publiée par un autre téléphone.
  void fusionnerVehiculeDistant(String id, Map<String, dynamic> d) {
    if (d['actif'] == false) {
      marquerRetiree(id);
      return;
    }
    if (vehicule(id) != null) return;
    try {
      _vehicules.add(
        Vehicule(
          id: id,
          nom: '${d['nom']}',
          type: _enum(TypeVehicule.values, d['type'], TypeVehicule.trottinette),
          loueur: Loueur(
            id: '${d['loueurId']}',
            nom: '${d['loueurNom'] ?? 'Loueur'}',
            type: _enum(
              TypeLoueur.values,
              d['loueurType'],
              TypeLoueur.particulier,
            ),
            telephone: '${d['loueurTelephone'] ?? ''}',
          ),
          prixDemiJournee: (d['prixDemiJournee'] as num).toInt(),
          prixJournee: (d['prixJournee'] as num).toInt(),
          caution: (d['caution'] as num).toInt(),
          quartier: '${d['quartier']}',
          adresseExacte: '${d['adresseExacte'] ?? d['quartier']}',
          latitude: (d['latitude'] as num).toDouble(),
          longitude: (d['longitude'] as num).toDouble(),
          joursDisponibles: {
            for (final j in (d['joursDisponibles'] as List? ?? const []))
              (j as num).toInt(),
          },
        ),
      );
      notifyListeners();
    } catch (erreur) {
      debugPrint('Annonce $id ignorée (format inattendu) : $erreur');
    }
  }

  /// Créneaux pris, tels que Firestore les connaît.
  void fusionnerVerrous(Map<String, String> verrous) {
    _verrousDistants
      ..clear()
      ..addAll(verrous);
    notifyListeners();
  }

  /// Réservation créée ou modifiée sur un autre téléphone : on l'ajoute ou
  /// on la met à jour, et on prévient l'utilisateur du changement.
  void fusionnerReservationDistante(String id, Map<String, dynamic> d) {
    final v = vehicule('${d['vehiculeId']}');
    if (v == null) return;
    final statut = _enum(
      StatutReservation.values,
      d['statut'],
      StatutReservation.enAttente,
    );
    var r = reservation(id);
    final nouvelle = r == null;
    final ancienStatut = r?.statut;
    if (r == null) {
      final jour = DateTime.tryParse('${d['jour']}');
      if (jour == null) return;
      r = Reservation(
        id: id,
        numero: '${d['numero'] ?? id}',
        vehicule: v,
        clientId: '${d['clientId'] ?? ''}',
        clientNom: '${d['clientNom'] ?? 'Client'}',
        clientTelephone: '${d['clientTelephone'] ?? ''}',
        jour: jour,
        creneau: _enum(Creneau.values, d['creneau'], Creneau.journee),
        creeLe: _dateLue(d['creeLe']) ?? DateTime.now(),
        statut: statut,
      );
      _reservations.add(r);
    }
    r.statut = statut;
    r.motifRefus = d['motifRefus'] as String?;
    final remise = d['remise'];
    if (remise is Map) {
      r.remise = EtatDesLieux(
        photos: (remise['photos'] as num? ?? 0).toInt(),
        cinVerifiee: remise['cinVerifiee'] == true,
        especesRecues: remise['especesRecues'] == true,
        date: _dateLue(remise['date']) ?? DateTime.now(),
      );
    }
    final contrat = d['contrat'];
    if (contrat is Map) {
      r.contrat = Contrat(
        numero: '${contrat['numero']}',
        signeLe: _dateLue(contrat['signeLe']) ?? DateTime.now(),
        envoyeA: [
          for (final e in (contrat['envoyeA'] as List? ?? const [])) '$e',
        ],
      );
    }
    final note = d['note'];
    if (note is num) r.note = note.toInt();

    if (nouvelle && statut == StatutReservation.enAttente) {
      _envoyerMessage(
        'loueur',
        'Nouvelle demande',
        '${r.clientNom} souhaite louer ${v.nom} (${r.creneau.libelle}).',
        r,
      );
    } else if (!nouvelle && ancienStatut != statut) {
      _messageDeTransition(r);
    }
    notifyListeners();
  }

  void _messageDeTransition(Reservation r) {
    final loueur = r.vehicule.loueur.nom;
    switch (r.statut) {
      case StatutReservation.acceptee:
        _envoyerMessage(
          'client',
          '$loueur a accepté',
          'Rendez-vous ${r.creneau.horaire} au ${r.vehicule.adresseExacte}. '
              'Apportez ${r.totalEspeces} DT en espèces et votre CIN.',
          r,
        );
      case StatutReservation.refusee:
        _envoyerMessage(
          'client',
          'Demande refusée',
          '$loueur ne peut pas : ${r.motifRefus ?? 'motif non précisé'}',
          r,
        );
      case StatutReservation.annulee:
        _envoyerMessage(
          'loueur',
          'Réservation annulée',
          '${r.clientNom} a annulé ${r.vehicule.nom} (${r.creneau.libelle}).',
          r,
        );
      case StatutReservation.enCours:
        _envoyerMessage(
          'client',
          'Contrat ${r.numero} signé',
          'La location commence. Le contrat est dans « Mes réservations ».',
          r,
        );
      case StatutReservation.terminee:
        _envoyerMessage(
          'loueur',
          'Véhicule rendu',
          '${r.clientNom} a rendu ${r.vehicule.nom}'
              '${r.note == null ? '' : ' et laissé ${r.note}/5'}.',
          r,
        );
      case StatutReservation.enAttente:
        break;
    }
  }

  /// Repart des données de démonstration (tests, changement de compte).
  void reinitialiser() {
    _vehicules
      ..clear()
      ..addAll(_vehiculesDemo());
    _reservations.clear();
    _messages.clear();
    _messagesVus = 0;
    _verrousDistants.clear();
    _annoncesRetirees.clear();
    _compteur = 411;
    notifyListeners();
  }

  Reservation _exiger(String id, StatutReservation attendu, String action) {
    final r = reservation(id);
    if (r == null) throw const ErreurMetier('Réservation introuvable.');
    if (r.statut != attendu) {
      throw ErreurMetier(
        'Impossible de $action : la réservation est « ${r.statut.libelle} ».',
      );
    }
    return r;
  }

  /// Le client signale un problème pendant la location (panne, accident…).
  /// Le signalement est enregistré et le loueur est prévenu.
  Future<void> signalerProbleme(
    String id, {
    required String type,
    required String description,
  }) async {
    final r = reservation(id);
    if (r == null) throw const ErreurMetier('Réservation introuvable.');
    if (r.statut != StatutReservation.enCours &&
        r.statut != StatutReservation.acceptee) {
      throw const ErreurMetier(
        'On ne peut signaler un problème que pendant une location.',
      );
    }
    final texte = description.trim();
    if (type == 'Autre' && texte.isEmpty) {
      throw const ErreurMetier('Décrivez le problème en quelques mots.');
    }
    final p = persistance;
    if (p != null) {
      try {
        await p
            .signaler(r, {
              'reservationId': r.id,
              'vehiculeId': r.vehicule.id,
              'auteurId': monUid,
              'loueurId': r.vehicule.loueur.id,
              'type': type,
              'description': texte,
              'creeLe': DateTime.now().toIso8601String(),
            })
            .timeout(delaiEnvoi);
      } catch (erreur) {
        throw ErreurMetier(messageErreurEnvoi(erreur));
      }
    }
    _envoyerMessage(
      'loueur',
      'Problème signalé : $type',
      '${r.clientNom} signale un problème sur ${r.vehicule.nom}'
          '${texte.isEmpty ? '.' : ' : $texte'}',
      r,
    );
    notifyListeners();
  }

  /// Nombre de messages déjà vus (pastille de la cloche).
  int _messagesVus = 0;

  /// Messages arrivés depuis la dernière ouverture de la liste.
  int get nonLus => _messages.length - _messagesVus;

  void marquerMessagesLus() {
    if (_messagesVus == _messages.length) return;
    _messagesVus = _messages.length;
    notifyListeners();
  }

  /// Information générale pour l'utilisateur (onglet Alertes).
  void ajouterInfo(String titre, String texte) {
    _messages.add(
      MessageApp(
        destinataire: 'client',
        titre: titre,
        texte: texte,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  /// Relance la connexion Firebase (branché par demarrerFirebase).
  Future<bool> Function()? reconnecter;

  void _envoyerMessage(
    String destinataire,
    String titre,
    String texte,
    Reservation r,
  ) {
    _messages.add(
      MessageApp(
        destinataire: destinataire,
        titre: titre,
        texte: texte,
        date: DateTime.now(),
        reservationId: r.id,
      ),
    );
  }

  static const _karim = Loueur(
    id: 'loueur-karim',
    nom: 'Karim M.',
    type: TypeLoueur.particulier,
    note: 4.9,
    nombreLocations: 12,
    telephone: '+216 22 111 222',
  );

  static const _cyclesEnnasr = Loueur(
    id: 'magasin-cycles-ennasr',
    nom: 'Cycles Ennasr',
    type: TypeLoueur.magasin,
    note: 4.7,
    nombreLocations: 86,
    telephone: '+216 71 333 444',
  );

  /// Mêmes identifiants que DonneesDemo.vehicules() et firebase/seed.
  static List<Vehicule> _vehiculesDemo() => const [
    Vehicule(
      id: 'demo-1',
      nom: 'Trottinette Xiaomi Mi 4',
      type: TypeVehicule.trottinette,
      loueur: _karim,
      prixDemiJournee: TarifsDemo.demiJournee,
      prixJournee: TarifsDemo.journee,
      caution: TarifsDemo.caution,
      quartier: 'Les Berges du Lac 2',
      adresseExacte: 'Rue du Lac Turkana, Les Berges du Lac 2, Tunis',
      latitude: 36.8450,
      longitude: 10.2730,
      autonomieKm: 30,
      batterie: 90,
    ),
    Vehicule(
      id: 'demo-2',
      nom: 'Vélo électrique urbain',
      type: TypeVehicule.velo,
      loueur: _cyclesEnnasr,
      prixDemiJournee: 15,
      prixJournee: 25,
      caution: TarifsDemo.caution,
      quartier: 'Ennasr',
      adresseExacte: 'Avenue Hédi Nouira, Ennasr 2, Ariana',
      latitude: 36.8620,
      longitude: 10.1640,
      autonomieKm: 50,
      batterie: 75,
      joursDisponibles: {1, 2, 3, 4, 5, 6},
    ),
    Vehicule(
      id: 'demo-3',
      nom: 'Trottinette Ninebot E2',
      type: TypeVehicule.trottinette,
      loueur: _karim,
      prixDemiJournee: TarifsDemo.demiJournee,
      prixJournee: TarifsDemo.journee,
      caution: TarifsDemo.caution,
      quartier: 'En Nekhilet, Ariana',
      adresseExacte: 'Rue Ibn Khaldoun, En Nekhilet, Ariana',
      latitude: 36.8940,
      longitude: 10.1870,
      autonomieKm: 25,
      vitesseMaxKmh: 20,
      batterie: 82,
    ),
    Vehicule(
      id: 'demo-4',
      nom: 'Vélo pliant 36 V',
      type: TypeVehicule.velo,
      loueur: _cyclesEnnasr,
      prixDemiJournee: 14,
      prixJournee: 22,
      caution: TarifsDemo.caution,
      quartier: 'Ariana Ville',
      adresseExacte: 'Avenue Habib Bourguiba, Ariana Ville',
      latitude: 36.8665,
      longitude: 10.1950,
      autonomieKm: 40,
      batterie: 64,
      joursDisponibles: {1, 2, 3, 4, 5, 6},
    ),
  ];
}

/// Copie des champs modifiables d'une réservation, pour revenir en arrière
/// quand l'enregistrement en ligne échoue.
class _EtatReservation {
  final StatutReservation statut;
  final String? motifRefus;
  final EtatDesLieux? remise;
  final Contrat? contrat;
  final int? note;

  _EtatReservation.de(Reservation r)
    : statut = r.statut,
      motifRefus = r.motifRefus,
      remise = r.remise,
      contrat = r.contrat,
      note = r.note;

  void restaurer(Reservation r) {
    r
      ..statut = statut
      ..motifRefus = motifRefus
      ..remise = remise
      ..contrat = contrat
      ..note = note;
  }
}
