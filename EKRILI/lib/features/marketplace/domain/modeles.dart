/// Modèle métier d'EKRILI, repris du diagramme de classes (Objectif 4).
///
/// Ces classes ne dépendent ni de Flutter ni du serveur : on peut les tester
/// seules, et Firestore utilise les mêmes champs (voir firebase/seed).
library;

/// Trottinette ou vélo électrique.
enum TypeVehicule {
  trottinette('Trottinette électrique'),
  velo('Vélo électrique');

  const TypeVehicule(this.libelle);
  final String libelle;
}

/// Un loueur est un particulier ou un magasin (diagramme de cas d'utilisation).
enum TypeLoueur {
  particulier('Particulier'),
  magasin('Magasin');

  const TypeLoueur(this.libelle);
  final String libelle;
}

/// Les trois créneaux proposés à la réservation.
enum Creneau {
  matin('Matin', '8 h – 13 h', 8, 13),
  apresMidi('Après-midi', '13 h – 18 h', 13, 18),
  journee('Journée', '8 h – 18 h', 8, 18);

  const Creneau(this.libelle, this.horaire, this.heureDebut, this.heureFin);
  final String libelle;
  final String horaire;
  final int heureDebut;
  final int heureFin;

  /// Deux créneaux du même jour se chevauchent : la journée bloque le matin
  /// et l'après-midi, et inversement.
  bool chevauche(Creneau autre) =>
      this == autre || this == Creneau.journee || autre == Creneau.journee;
}

/// États d'une réservation (diagrammes de séquence 2, 3 et 4).
enum StatutReservation {
  enAttente('En attente'),
  acceptee('Acceptée'),
  refusee('Refusée'),
  annulee('Annulée'),
  enCours('En cours'),
  terminee('Terminée');

  const StatutReservation(this.libelle);
  final String libelle;

  /// Un créneau est bloqué tant que la demande n'est ni refusée, ni annulée,
  /// ni terminée.
  bool get bloqueLeCreneau =>
      this == enAttente || this == acceptee || this == enCours;
}

class Loueur {
  final String id;
  final String nom;
  final TypeLoueur type;
  final double note;
  final int nombreLocations;
  final String telephone;

  const Loueur({
    required this.id,
    required this.nom,
    required this.type,
    this.note = 4.8,
    this.nombreLocations = 0,
    this.telephone = '',
  });

  String get initiale => nom.isEmpty ? '?' : nom.substring(0, 1).toUpperCase();
  bool get estMagasin => type == TypeLoueur.magasin;
}

class Vehicule {
  final String id;
  final String nom;
  final TypeVehicule type;
  final Loueur loueur;
  final int prixDemiJournee;
  final int prixJournee;
  final int caution;

  /// Quartier affiché à tous.
  final String quartier;

  /// Adresse exacte, montrée au client seulement après acceptation.
  final String adresseExacte;
  final double latitude;
  final double longitude;
  final int autonomieKm;
  final int vitesseMaxKmh;
  final int batterie;

  /// Jours où le loueur ouvre ses créneaux (1 = lundi … 7 = dimanche).
  final Set<int> joursDisponibles;

  const Vehicule({
    required this.id,
    required this.nom,
    required this.type,
    required this.loueur,
    required this.prixDemiJournee,
    required this.prixJournee,
    required this.caution,
    required this.quartier,
    required this.adresseExacte,
    required this.latitude,
    required this.longitude,
    this.autonomieKm = 25,
    this.vitesseMaxKmh = 25,
    this.batterie = 100,
    this.joursDisponibles = const {1, 2, 3, 4, 5, 6, 7},
  });

  int prixPour(Creneau creneau) =>
      creneau == Creneau.journee ? prixJournee : prixDemiJournee;

  bool disponibleLe(DateTime jour) => joursDisponibles.contains(jour.weekday);

  Vehicule copyWith({Set<int>? joursDisponibles}) => Vehicule(
        id: id,
        nom: nom,
        type: type,
        loueur: loueur,
        prixDemiJournee: prixDemiJournee,
        prixJournee: prixJournee,
        caution: caution,
        quartier: quartier,
        adresseExacte: adresseExacte,
        latitude: latitude,
        longitude: longitude,
        autonomieKm: autonomieKm,
        vitesseMaxKmh: vitesseMaxKmh,
        batterie: batterie,
        joursDisponibles: joursDisponibles ?? this.joursDisponibles,
      );
}

/// Ce que le loueur constate à la remise (séquence 4).
class EtatDesLieux {
  final int photos;
  final bool cinVerifiee;
  final bool especesRecues;
  final DateTime date;

  const EtatDesLieux({
    required this.photos,
    required this.cinVerifiee,
    required this.especesRecues,
    required this.date,
  });
}

/// Contrat signé à la remise, envoyé par email aux deux parties.
class Contrat {
  final String numero;
  final DateTime signeLe;
  final List<String> envoyeA;

  const Contrat({
    required this.numero,
    required this.signeLe,
    required this.envoyeA,
  });
}

class Reservation {
  final String id;
  final String numero;
  final Vehicule vehicule;

  /// Identifiant Firebase du client (vide en mode local).
  final String clientId;
  final String clientNom;
  final String clientTelephone;
  final DateTime jour;
  final Creneau creneau;
  final DateTime creeLe;
  StatutReservation statut;
  String? motifRefus;
  EtatDesLieux? remise;
  Contrat? contrat;
  int? note;

  Reservation({
    required this.id,
    required this.numero,
    required this.vehicule,
    this.clientId = '',
    required this.clientNom,
    required this.clientTelephone,
    required this.jour,
    required this.creneau,
    required this.creeLe,
    this.statut = StatutReservation.enAttente,
  });

  int get prix => vehicule.prixPour(creneau);
  int get caution => vehicule.caution;

  /// Montant à remettre en espèces au loueur : location + caution.
  int get totalEspeces => prix + caution;

  /// L'adresse exacte n'est révélée qu'après acceptation (séquence 3).
  bool get adresseVisible =>
      statut == StatutReservation.acceptee ||
      statut == StatutReservation.enCours ||
      statut == StatutReservation.terminee;
}

/// Message push reçu dans l'application (« envoyerMessage » des séquences).
class MessageApp {
  final String destinataire; // 'client' ou 'loueur'
  final String titre;
  final String texte;
  final DateTime date;
  final String? reservationId;

  const MessageApp({
    required this.destinataire,
    required this.titre,
    required this.texte,
    required this.date,
    this.reservationId,
  });
}

/// Erreur métier affichée telle quelle à l'utilisateur.
class ErreurMetier implements Exception {
  final String message;
  const ErreurMetier(this.message);

  @override
  String toString() => message;
}
