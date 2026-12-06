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
class MarketplaceStore extends ChangeNotifier {
  /// Instance utilisée par l'application.
  static final MarketplaceStore instance = MarketplaceStore();

  MarketplaceStore() {
    _vehicules.addAll(_vehiculesDemo());
  }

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
    final estVelo = scooter.name.toLowerCase().contains('vélo') ||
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

  /// Le créneau est-il encore libre ? (cas « Réserver un créneau », A1)
  bool creneauLibre(Vehicule vehicule, DateTime jour, Creneau creneau) {
    if (!vehicule.disponibleLe(jour)) return false;
    final j = _jourSeul(jour);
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
      final dejaReserve = resultat[ecart] == StatutReservation.acceptee ||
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
  }) {
    final aujourdHui = _jourSeul(DateTime.now());
    if (_jourSeul(jour).isBefore(aujourdHui)) {
      throw const ErreurMetier('Choisissez une date à partir d’aujourd’hui.');
    }
    if (!creneauLibre(vehicule, jour, creneau)) {
      throw const ErreurMetier(
        'Ce créneau vient d’être réservé. Choisissez-en un autre.',
      );
    }
    _compteur++;
    final reservation = Reservation(
      id: 'res-$_compteur',
      numero: 'EK-${DateTime.now().year}-${_compteur.toString().padLeft(4, '0')}',
      vehicule: vehicule,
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
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Séquence 4 : remise, contrat, retour
  // ---------------------------------------------------------------------

  void enregistrerRemise(String id, EtatDesLieux etat) {
    final r = _exiger(id, StatutReservation.acceptee, 'remettre');
    if (etat.photos < 4) {
      throw const ErreurMetier('Prenez les 4 photos du véhicule.');
    }
    if (!etat.cinVerifiee) {
      throw const ErreurMetier('Comparez la CIN du client à sa carte.');
    }
    if (!etat.especesRecues) {
      throw const ErreurMetier('Confirmez que les espèces sont reçues.');
    }
    r.remise = etat;
    notifyListeners();
  }

  /// Signature du contrat : la location commence et le contrat part par
  /// email aux deux parties (envoyé par une Cloud Function avec Firebase).
  Contrat signerContrat(String id, {required String emailClient}) {
    final r = _exiger(id, StatutReservation.acceptee, 'signer');
    if (r.remise == null) {
      throw const ErreurMetier('Faites d’abord l’état des lieux.');
    }
    final contrat = Contrat(
      numero: r.numero,
      signeLe: DateTime.now(),
      envoyeA: [
        if (emailClient.trim().isNotEmpty) emailClient.trim(),
        '${r.vehicule.loueur.id}@ekrili.tn',
      ],
    );
    r.contrat = contrat;
    r.statut = StatutReservation.enCours;
    _envoyerMessage(
      'client',
      'Contrat ${contrat.numero} signé',
      'Le contrat a été envoyé par email aux deux parties.',
      r,
    );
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
    notifyListeners();
  }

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
  }) {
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
      id: 'annonce-${_vehicules.length + 1}',
      nom: nom.trim(),
      type: type,
      loueur: _karim,
      prixDemiJournee: prixDemiJournee,
      prixJournee: prixJournee,
      caution: caution,
      quartier: quartier,
      adresseExacte: '12 rue des Jasmins, $quartier',
      latitude: 36.8940,
      longitude: 10.1870,
      joursDisponibles: joursDisponibles,
    );
    _vehicules.add(v);
    notifyListeners();
    return v;
  }

  /// Pour les tests : repart des données de démonstration.
  @visibleForTesting
  void reinitialiser() {
    _vehicules
      ..clear()
      ..addAll(_vehiculesDemo());
    _reservations.clear();
    _messages.clear();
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
