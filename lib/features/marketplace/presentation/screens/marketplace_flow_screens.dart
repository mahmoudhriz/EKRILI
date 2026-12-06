import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/demo/donnees_demo.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/marketplace/domain/tarifs_demo.dart';
import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MarketplacePaths {
  static const listing = '/listing';
  static const booking = '/booking';
  static const bookingSent = '/booking-sent';
  static const owner = '/owner-dashboard';
  static const handover = '/handover';
  static const contract = '/rental-contract';
  static const active = '/rental-active';
  static const rentalReturn = '/rental-return';
  static const publish = '/publish-listing';
  static const admin = '/admin';
  static const reservations = '/mes-reservations';
}

MarketplaceStore get _store => MarketplaceStore.instance;

/// Revient à l'écran précédent, ou à [repli] s'il n'y en a pas (lien ouvert
/// directement, page web rechargée).
void retourOu(BuildContext context, String repli) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(repli);
  }
}

/// Identité de l'utilisateur connecté, lue dans le stockage local.
({String nom, String telephone, String email}) clientConnecte() {
  try {
    final user = getIt<StorageService>().getUser();
    if (user != null) {
      final initiale = user.lastName.trim().isEmpty
          ? ''
          : ' ${user.lastName.trim().substring(0, 1)}.';
      final nom = '${user.firstName.trim()}$initiale'.trim();
      return (
        nom: nom.isEmpty ? 'Client' : nom,
        telephone: user.phoneNumber,
        email: user.email,
      );
    }
  } catch (_) {
    // Pas encore de stockage (tests) : on garde un client anonyme.
  }
  return (nom: 'Client', telephone: '', email: '');
}

const _joursCourts = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
const _joursLongs = [
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];
const _mois = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String dateLongue(DateTime date) =>
    '${_joursLongs[date.weekday - 1]} ${date.day} ${_mois[date.month - 1]}';

String _heure(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

void _afficherErreur(BuildContext context, Object erreur) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        erreur is ErreurMetier ? erreur.message : 'Erreur : $erreur',
      ),
      backgroundColor: PrototypeColors.coral,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

void _afficherInfo(BuildContext context, String texte) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(texte), behavior: SnackBarBehavior.floating),
  );
}

/// Couleur associée à chaque statut : toujours accompagnée du texte, pour ne
/// pas reposer sur la couleur seule (signifiance des codes).
Color couleurStatut(StatutReservation statut) => switch (statut) {
  StatutReservation.enAttente => const Color(0xFFA86A07),
  StatutReservation.acceptee => const Color(0xFF0B8A63),
  StatutReservation.enCours => const Color(0xFF0A7FA0),
  StatutReservation.terminee => PrototypeColors.muted,
  StatutReservation.refusee => PrototypeColors.coral,
  StatutReservation.annulee => PrototypeColors.coral,
};

class StatutBadge extends StatelessWidget {
  final StatutReservation statut;

  const StatutBadge({super.key, required this.statut});

  @override
  Widget build(BuildContext context) {
    final couleur = couleurStatut(statut);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: couleur),
          const SizedBox(width: 5),
          Text(
            statut.libelle,
            style: TextStyle(
              color: couleur,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _iconeType(TypeVehicule type) => type == TypeVehicule.velo
    ? Icons.electric_bike
    : Icons.electric_scooter;

/// Demande de confirmation avant une action importante (contrôle explicite).
Future<bool> _confirmer(
  BuildContext context, {
  required String titre,
  required String texte,
  required String action,
  String annuler = 'Retour',
}) async {
  final reponse = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(
        titre,
        style: const TextStyle(
          color: PrototypeColors.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Text(
        texte,
        style: const TextStyle(color: PrototypeColors.ink, height: 1.45),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            annuler,
            style: const TextStyle(color: PrototypeColors.muted),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(backgroundColor: PrototypeColors.ink),
          child: Text(action),
        ),
      ],
    ),
  );
  return reponse == true;
}

// ===========================================================================
// Fiche du véhicule
// ===========================================================================

class ListingDetailScreen extends StatelessWidget {
  final Vehicule vehicule;

  const ListingDetailScreen({super.key, required this.vehicule});

  @override
  Widget build(BuildContext context) {
    final loueur = vehicule.loueur;
    return _RentalPage(
      title: 'Détail de l’annonce',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Choisir un créneau',
        icon: Icons.arrow_forward_rounded,
        onPressed: () => context.push(MarketplacePaths.booking, extra: vehicule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFFE2F6FB), Color(0xFFE3F8F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: PrototypeScooterArt(
                size: 168,
                bicycle: vehicule.type == TypeVehicule.velo,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            vehicule.nom,
            style: const TextStyle(
              color: PrototypeColors.ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                _iconeType(vehicule.type),
                size: 17,
                color: PrototypeColors.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${vehicule.type.libelle} · ${vehicule.quartier}',
                  style: const TextStyle(
                    color: PrototypeColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _SpecCard(
                icon: Icons.route_rounded,
                value: '${vehicule.autonomieKm} km',
                label: 'autonomie',
              ),
              const SizedBox(width: 8),
              _SpecCard(
                icon: Icons.speed_rounded,
                value: '${vehicule.vitesseMaxKmh} km/h',
                label: 'vitesse max.',
              ),
              const SizedBox(width: 8),
              _SpecCard(
                icon: Icons.battery_5_bar_rounded,
                value: '${vehicule.batterie} %',
                label: 'batterie',
              ),
            ],
          ),
          const SizedBox(height: 18),
          _WhiteCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: loueur.estMagasin
                      ? const Color(0xFFEDE7FB)
                      : PrototypeColors.soft,
                  child: loueur.estMagasin
                      ? const Icon(
                          Icons.storefront_outlined,
                          color: Color(0xFF6B4FD8),
                        )
                      : Text(
                          loueur.initiale,
                          style: const TextStyle(
                            color: PrototypeColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loueur.nom,
                        style: const TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          PrototypeBadge(label: loueur.type.libelle),
                          const PrototypeBadge(label: 'Téléphone'),
                          const PrototypeBadge(label: 'CIN'),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    PrototypeRating(
                      value: loueur.note.toStringAsFixed(1).replaceAll('.', ','),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${loueur.nombreLocations} locations',
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _PriceCard(
                label: 'Demi-journée',
                price: '${vehicule.prixDemiJournee} DT',
              ),
              const SizedBox(width: 8),
              _PriceCard(label: 'Journée', price: '${vehicule.prixJournee} DT'),
              const SizedBox(width: 8),
              _PriceCard(
                label: 'Caution',
                price: '${vehicule.caution} DT',
                muted: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _Notice(
            icon: Icons.lock_outline_rounded,
            text: 'Adresse exacte visible après acceptation de la demande.',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ===========================================================================
// Séquence 2 : choisir un créneau et envoyer la demande
// ===========================================================================

class BookingSlotScreen extends StatefulWidget {
  final Vehicule vehicule;

  const BookingSlotScreen({super.key, required this.vehicule});

  @override
  State<BookingSlotScreen> createState() => _BookingSlotScreenState();
}

class _BookingSlotScreenState extends State<BookingSlotScreen> {
  /// Les sept prochains jours, à partir d'aujourd'hui.
  final List<DateTime> _jours = List.generate(7, (index) {
    final maintenant = DateTime.now();
    return DateTime(maintenant.year, maintenant.month, maintenant.day + index);
  });

  int _jour = 1;
  Creneau? _creneau;
  bool _envoiEnCours = false;

  Vehicule get _vehicule => widget.vehicule;

  @override
  void initState() {
    super.initState();
    _jour = _jours.indexWhere(
      (jour) =>
          jour.isAfter(_jours.first) && _premierCreneauLibre(jour) != null,
    );
    if (_jour < 0) _jour = 0;
    _creneau = _premierCreneauLibre(_jours[_jour]);
  }

  /// La journée d'abord, sinon une demi-journée encore libre.
  Creneau? _premierCreneauLibre(DateTime jour) {
    for (final creneau in const [
      Creneau.journee,
      Creneau.apresMidi,
      Creneau.matin,
    ]) {
      if (_store.creneauLibre(_vehicule, jour, creneau)) return creneau;
    }
    return null;
  }

  void _choisirJour(int index) {
    setState(() {
      _jour = index;
      final actuel = _creneau;
      if (actuel == null ||
          !_store.creneauLibre(_vehicule, _jours[index], actuel)) {
        _creneau = _premierCreneauLibre(_jours[index]);
      }
    });
  }

  Future<void> _confirmerEtEnvoyer() async {
    final creneau = _creneau;
    if (creneau == null) return;
    final prix = _vehicule.prixPour(creneau);
    final jour = _jours[_jour];
    final ok = await _confirmer(
      context,
      titre: 'Envoyer la demande ?',
      texte:
          '${_vehicule.nom}\n'
          '${dateLongue(jour)} · ${creneau.libelle} (${creneau.horaire})\n\n'
          'Location : $prix DT\n'
          'Caution : ${_vehicule.caution} DT, rendue au retour\n'
          'À remettre en espèces : ${prix + _vehicule.caution} DT',
      action: 'Confirmer',
      annuler: 'Modifier',
    );
    if (!ok || !mounted) return;
    setState(() => _envoiEnCours = true);
    try {
      final client = clientConnecte();
      final reservation = await _store.demanderReservationEnLigne(
        vehicule: _vehicule,
        jour: jour,
        creneau: creneau,
        clientNom: client.nom,
        clientTelephone: client.telephone,
      );
      if (mounted) {
        context.pushReplacement(
          MarketplacePaths.bookingSent,
          extra: reservation,
        );
      }
    } catch (erreur) {
      if (mounted) {
        _afficherErreur(context, erreur);
        setState(() {
          _envoiEnCours = false;
          _creneau = _premierCreneauLibre(jour);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final jour = _jours[_jour];
    final creneau = _creneau;
    final prix = creneau == null ? 0 : _vehicule.prixPour(creneau);

    return _RentalPage(
      title: 'Réserver',
      subtitle: '${_vehicule.nom} · ${_vehicule.loueur.nom}',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: _envoiEnCours ? 'Envoi…' : 'Envoyer la demande',
        onPressed: creneau == null || _envoiEnCours
            ? null
            : _confirmerEtEnvoyer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _jours.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final date = _jours[index];
                final selected = _jour == index;
                final ouvert = _vehicule.disponibleLe(date);
                return InkWell(
                  onTap: ouvert ? () => _choisirJour(index) : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 58,
                    decoration: BoxDecoration(
                      color: selected
                          ? PrototypeColors.ink
                          : ouvert
                          ? Colors.white
                          : PrototypeColors.background,
                      border: Border.all(
                        color: selected
                            ? PrototypeColors.ink
                            : PrototypeColors.line,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          index == 0
                              ? 'Auj.'
                              : _joursCourts[date.weekday - 1],
                          style: TextStyle(
                            color: selected
                                ? Colors.white70
                                : PrototypeColors.muted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ouvert ? '${date.day}' : 'Fermé',
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : ouvert
                                ? PrototypeColors.ink
                                : PrototypeColors.muted,
                            fontSize: ouvert ? 17 : 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          _SectionLabel('Créneau du ${dateLongue(jour)}'),
          const SizedBox(height: 9),
          for (final option in Creneau.values) ...[
            Builder(
              builder: (context) {
                final libre = _store.creneauLibre(_vehicule, jour, option);
                return _SlotOption(
                  title: option.libelle,
                  time: libre ? option.horaire : '${option.horaire} · réservé',
                  price: libre ? '${_vehicule.prixPour(option)} DT' : '',
                  icon: switch (option) {
                    Creneau.matin => Icons.wb_sunny_outlined,
                    Creneau.apresMidi => Icons.wb_twilight_rounded,
                    Creneau.journee => Icons.wb_sunny_rounded,
                  },
                  disabled: !libre,
                  selected: creneau == option,
                  onTap: libre
                      ? () => setState(() => _creneau = option)
                      : () {},
                );
              },
            ),
            const SizedBox(height: 8),
          ],
          if (creneau == null)
            const _Notice(
              icon: Icons.event_busy_outlined,
              text: 'Plus aucun créneau libre ce jour-là : choisissez un autre jour.',
            )
          else
            const _Notice(
              icon: Icons.keyboard_return_rounded,
              text: 'Retour au lieu de prise, avant la fin du créneau.',
            ),
          const SizedBox(height: 14),
          if (creneau != null)
            _WhiteCard(
              child: Column(
                children: [
                  _PriceLine(
                    label: 'Location · ${creneau.libelle}',
                    value: '$prix DT',
                  ),
                  const SizedBox(height: 10),
                  _PriceLine(
                    label: 'Caution · rendue au retour',
                    value: '${_vehicule.caution} DT',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 11),
                    child: Divider(height: 1, color: PrototypeColors.line),
                  ),
                  _PriceLine(
                    label: 'À remettre en espèces',
                    value: '${prix + _vehicule.caution} DT',
                    strong: true,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'Rien n’est payé dans l’application : vous réglez ${_vehicule.loueur.nom} en main propre, à la remise.',
            style: const TextStyle(
              color: PrototypeColors.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ===========================================================================
// Suivi d'une demande (client)
// ===========================================================================

class BookingSentScreen extends StatelessWidget {
  final Reservation reservation;

  const BookingSentScreen({super.key, required this.reservation});

  Future<void> _annuler(BuildContext context) async {
    final ok = await _confirmer(
      context,
      titre: 'Annuler la réservation ?',
      texte:
          '${reservation.vehicule.nom}, ${dateLongue(reservation.jour)} · '
          '${reservation.creneau.libelle}.\n'
          '${reservation.vehicule.loueur.nom} sera prévenu et le créneau sera libéré.',
      action: 'Annuler la réservation',
      annuler: 'Garder',
    );
    if (!ok || !context.mounted) return;
    try {
      _store.annuler(reservation.id);
      _afficherInfo(context, 'Réservation annulée.');
    } catch (erreur) {
      _afficherErreur(context, erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final r = reservation;
        final loueur = r.vehicule.loueur.nom;
        final (icone, couleur, titre, texte) = switch (r.statut) {
          StatutReservation.enAttente => (
            Icons.send_rounded,
            const Color(0xFF0B8A63),
            'Demande envoyée à $loueur',
            'Vous recevrez un message dès sa réponse.',
          ),
          StatutReservation.acceptee => (
            Icons.check_circle_rounded,
            const Color(0xFF0B8A63),
            '$loueur a accepté',
            'Présentez-vous avec votre CIN et ${r.totalEspeces} DT en espèces.',
          ),
          StatutReservation.refusee => (
            Icons.cancel_outlined,
            PrototypeColors.coral,
            'Demande refusée',
            'Motif : ${r.motifRefus ?? 'non précisé'}',
          ),
          StatutReservation.annulee => (
            Icons.event_busy_outlined,
            PrototypeColors.coral,
            'Réservation annulée',
            'Le créneau a été libéré.',
          ),
          StatutReservation.enCours => (
            Icons.electric_scooter,
            const Color(0xFF0A7FA0),
            'Location en cours',
            'À rendre avant ${r.creneau.heureFin} h.',
          ),
          StatutReservation.terminee => (
            Icons.flag_rounded,
            PrototypeColors.muted,
            'Location terminée',
            'Merci pour votre note.',
          ),
        };
        final annulable =
            r.statut == StatutReservation.enAttente ||
            r.statut == StatutReservation.acceptee;

        return _RentalPage(
          title: 'Suivi de la demande',
          subtitle: r.numero,
          onBack: () => retourOu(context, MarketplacePaths.reservations),
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (r.statut == StatutReservation.enAttente)
                PrototypePrimaryButton(
                  label: 'Voir côté loueur (démo)',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => context.push(MarketplacePaths.owner),
                )
              else
                PrototypePrimaryButton(
                  label: 'Mes réservations',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () => context.go(MarketplacePaths.reservations),
                ),
              if (annulable)
                TextButton(
                  onPressed: () => _annuler(context),
                  child: const Text(
                    'Annuler la réservation',
                    style: TextStyle(color: PrototypeColors.coral),
                  ),
                )
              else
                TextButton(
                  onPressed: () => context.go('/home'),
                  child: const Text(
                    'Retour à l’exploration',
                    style: TextStyle(color: PrototypeColors.muted),
                  ),
                ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: couleur.withValues(alpha: .12),
                ),
                child: Icon(icone, size: 40, color: couleur),
              ),
              const SizedBox(height: 18),
              Text(
                titre,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: PrototypeColors.ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                texte,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: PrototypeColors.muted,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              _WhiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.vehicule.nom,
                            style: const TextStyle(
                              color: PrototypeColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatutBadge(statut: r.statut),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _RequestLine(
                      icon: Icons.event_outlined,
                      text:
                          '${dateLongue(r.jour)} · ${r.creneau.libelle} · ${r.creneau.horaire}',
                    ),
                    _RequestLine(
                      icon: Icons.payments_outlined,
                      text:
                          '${r.prix} DT + ${r.caution} DT de caution, en espèces',
                    ),
                    _RequestLine(
                      icon: r.adresseVisible
                          ? Icons.location_on_outlined
                          : Icons.lock_outline_rounded,
                      text: r.adresseVisible
                          ? r.vehicule.adresseExacte
                          : '${r.vehicule.quartier} · adresse exacte après acceptation',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _Timeline(reservation: r),
            ],
          ),
        );
      },
    );
  }
}

// ===========================================================================
// Séquence 3 : espace loueur, accepter ou refuser
// ===========================================================================

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  Future<void> _refuser(BuildContext context, Reservation r) async {
    final motif = await showDialog<String>(
      context: context,
      builder: (_) => _MotifRefusDialog(reservation: r),
    );
    if (motif == null || !context.mounted) return;
    try {
      _store.refuser(r.id, motif);
      _afficherInfo(context, 'Demande refusée. ${r.clientNom} est prévenu(e).');
    } catch (erreur) {
      _afficherErreur(context, erreur);
    }
  }

  void _accepter(BuildContext context, Reservation r) {
    try {
      _store.accepter(r.id);
      _afficherInfo(
        context,
        'Demande acceptée. ${r.clientNom} reçoit l’adresse de prise.',
      );
    } catch (erreur) {
      _afficherErreur(context, erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        // Seulement ce que ce téléphone a le droit de gérer en tant que loueur.
        final demandes = _store.demandesEnAttente
            .where((r) => _store.gereLoueur(r.vehicule.loueur))
            .toList();
        final aVenir = _store.reservations
            .where(
              (r) =>
                  _store.gereLoueur(r.vehicule.loueur) &&
                  (r.statut == StatutReservation.acceptee ||
                      r.statut == StatutReservation.enCours),
            )
            .toList();
        final mesVehicules = _store.vehicules
            .where((v) => _store.gereLoueur(v.loueur))
            .toList();

        return _RentalPage(
          title: 'Espace loueur',
          onBack: () => retourOu(context, '/home'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: PrototypeColors.line),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => context.go('/home'),
                        child: const _ModeChip(label: 'Client', selected: false),
                      ),
                    ),
                    const Expanded(
                      child: _ModeChip(label: 'Loueur', selected: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Demandes reçues',
                      style: TextStyle(
                        color: PrototypeColors.ink,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (demandes.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1D6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        demandes.length == 1
                            ? '1 nouvelle'
                            : '${demandes.length} nouvelles',
                        style: const TextStyle(
                          color: Color(0xFFA86A07),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (demandes.isEmpty)
                const _Notice(
                  icon: Icons.inbox_outlined,
                  text:
                      'Aucune demande en attente. Les nouvelles demandes arrivent ici.',
                ),
              for (final r in demandes) ...[
                _WhiteCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: const Color(0xFFFFE6E0),
                            child: Text(
                              r.clientNom.substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                color: PrototypeColors.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.clientNom,
                                  style: const TextStyle(
                                    color: PrototypeColors.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Wrap(
                                  spacing: 5,
                                  children: [
                                    PrototypeBadge(label: 'Téléphone'),
                                    PrototypeBadge(label: 'CIN'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'reçue à ${_heure(r.creeLe)}',
                            style: const TextStyle(
                              color: PrototypeColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _RequestLine(
                        icon: _iconeType(r.vehicule.type),
                        text: '${r.vehicule.nom} · ${r.vehicule.loueur.nom}',
                      ),
                      _RequestLine(
                        icon: Icons.event_outlined,
                        text:
                            '${dateLongue(r.jour)} · ${r.creneau.libelle} · ${r.creneau.horaire}',
                      ),
                      _RequestLine(
                        icon: Icons.payments_outlined,
                        text:
                            '${r.prix} DT + ${r.caution} DT de caution, en espèces',
                      ),
                      const SizedBox(height: 6),
                      _Notice(
                        icon: Icons.info_outline,
                        text:
                            'En acceptant, ${r.clientNom} voit votre numéro et l’adresse de prise.',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _refuser(context, r),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: PrototypeColors.ink,
                                minimumSize: const Size.fromHeight(48),
                                side: const BorderSide(
                                  color: PrototypeColors.line,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text('Refuser'),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _accepter(context, r),
                              style: FilledButton.styleFrom(
                                backgroundColor: PrototypeColors.ink,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text('Accepter'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (aVenir.isNotEmpty) ...[
                const SizedBox(height: 12),
                const _SectionLabel('Remises à venir et locations en cours'),
                const SizedBox(height: 8),
                for (final r in aVenir) ...[
                  _WhiteCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${r.clientNom} · ${r.vehicule.nom}',
                                style: const TextStyle(
                                  color: PrototypeColors.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${dateLongue(r.jour)} · ${r.creneau.horaire}',
                                style: const TextStyle(
                                  color: PrototypeColors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StatutBadge(statut: r.statut),
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: () => context.push(
                            r.statut == StatutReservation.acceptee
                                ? MarketplacePaths.handover
                                : MarketplacePaths.active,
                            extra: r,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: PrototypeColors.ink,
                          ),
                          child: Text(
                            r.statut == StatutReservation.acceptee
                                ? 'Faire la remise'
                                : 'Suivre',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
              const SizedBox(height: 18),
              PrototypeSectionTitle(
                title: 'Mes véhicules',
                action: '+ Ajouter',
                onAction: () => context.push(MarketplacePaths.publish),
              ),
              const SizedBox(height: 8),
              for (final v in mesVehicules) ...[
                _VehicleListTile(
                  vehicule: v,
                  occupation: _store.occupationSemaine(v),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 4),
              const Wrap(
                spacing: 10,
                children: [
                  _LegendItem(color: Color(0xFF0FA57A), label: 'réservé'),
                  _LegendItem(color: PrototypeColors.gold, label: 'demande'),
                  _LegendItem(color: PrototypeColors.line, label: 'libre'),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

/// Motif obligatoire pour un refus (séquence 3 corrigée).
class _MotifRefusDialog extends StatefulWidget {
  final Reservation reservation;

  const _MotifRefusDialog({required this.reservation});

  @override
  State<_MotifRefusDialog> createState() => _MotifRefusDialogState();
}

class _MotifRefusDialogState extends State<_MotifRefusDialog> {
  final TextEditingController _motif = TextEditingController();
  static const _suggestions = [
    'Véhicule indisponible ce jour-là',
    'En réparation',
    'Créneau déjà promis',
  ];

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valide = _motif.text.trim().isNotEmpty;
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text(
        'Refuser la demande',
        style: TextStyle(color: PrototypeColors.ink, fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.reservation.clientNom} recevra ce motif.',
            style: const TextStyle(color: PrototypeColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in _suggestions)
                ActionChip(
                  label: Text(s, style: const TextStyle(fontSize: 11)),
                  onPressed: () => setState(() => _motif.text = s),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _motif,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration('Motif du refus'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Retour',
            style: TextStyle(color: PrototypeColors.muted),
          ),
        ),
        FilledButton(
          onPressed: valide
              ? () => Navigator.pop(context, _motif.text.trim())
              : null,
          style: FilledButton.styleFrom(backgroundColor: PrototypeColors.coral),
          child: const Text('Refuser'),
        ),
      ],
    );
  }
}

// ===========================================================================
// Séquence 4 : remise du véhicule (état des lieux)
// ===========================================================================

class VehicleHandoverScreen extends StatefulWidget {
  final Reservation reservation;

  const VehicleHandoverScreen({super.key, required this.reservation});

  @override
  State<VehicleHandoverScreen> createState() => _VehicleHandoverScreenState();
}

class _VehicleHandoverScreenState extends State<VehicleHandoverScreen> {
  static const _faces = ['Avant', 'Arrière', 'Côté gauche', 'Côté droit'];
  final Map<int, DateTime> _photos = {};
  final List<bool> _checks = List.filled(6, false);

  bool get _complete =>
      _photos.length == _faces.length && _checks.every((checked) => checked);

  void _continuer() {
    final r = widget.reservation;
    try {
      _store.enregistrerRemise(
        r.id,
        EtatDesLieux(
          photos: _photos.length,
          cinVerifiee: _checks[3],
          especesRecues: _checks[5],
          date: DateTime.now(),
        ),
      );
      context.push(MarketplacePaths.contract, extra: r);
    } catch (erreur) {
      _afficherErreur(context, erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reservation;
    final labels = [
      'Freins avant et arrière',
      'Éclairage et klaxon',
      'Batterie vérifiée (${r.vehicule.batterie} %)',
      'CIN de ${r.clientNom} comparée à sa carte',
      'Casque proposé au client',
      'Espèces reçues : ${r.totalEspeces} DT',
    ];
    final restant =
        (_faces.length - _photos.length) + _checks.where((c) => !c).length;

    return _RentalPage(
      title: 'État des lieux',
      subtitle: '${r.clientNom} · ${r.vehicule.nom}',
      onBack: () => context.pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_complete)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                restant == 1
                    ? 'Il reste 1 élément à valider'
                    : 'Il reste $restant éléments à valider',
                style: const TextStyle(
                  color: PrototypeColors.coral,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          PrototypePrimaryButton(
            label: 'Continuer vers le contrat',
            onPressed: _complete ? _continuer : null,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StepProgress(
            current: 1,
            total: 2,
            label: 'Remise · étape 1 sur 2',
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Photos du véhicule (4)'),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.45,
            children: List.generate(_faces.length, (index) {
              final prise = _photos[index];
              return InkWell(
                onTap: () => setState(() {
                  if (prise == null) {
                    _photos[index] = DateTime.now();
                  } else {
                    _photos.remove(index);
                  }
                }),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: prise != null ? PrototypeColors.soft : Colors.white,
                    border: Border.all(
                      color: prise != null
                          ? const Color(0xFF14B87A)
                          : PrototypeColors.cyan,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        prise != null
                            ? Icons.check_circle_rounded
                            : Icons.add_a_photo_outlined,
                        color: prise != null
                            ? const Color(0xFF14B87A)
                            : PrototypeColors.cyan,
                        size: 26,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _faces[index],
                        style: const TextStyle(
                          color: PrototypeColors.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        prise != null ? 'Prise à ${_heure(prise)}' : 'Toucher pour photographier',
                        style: const TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          const _SectionLabel('Check-list de sécurité'),
          const SizedBox(height: 8),
          _WhiteCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: List.generate(labels.length, (index) {
                return CheckboxListTile(
                  value: _checks[index],
                  onChanged: (value) =>
                      setState(() => _checks[index] = value ?? false),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: const Color(0xFF14B87A),
                  title: Text(
                    labels[index],
                    style: const TextStyle(
                      color: PrototypeColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          const _Notice(
            icon: Icons.info_outline,
            text:
                'Les photos sont des éléments de preuve pour les deux parties.',
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ===========================================================================
// Séquence 4 : contrat, signature et envoi par email
// ===========================================================================

class RentalContractScreen extends StatefulWidget {
  final Reservation reservation;

  const RentalContractScreen({super.key, required this.reservation});

  @override
  State<RentalContractScreen> createState() => _RentalContractScreenState();
}

class _RentalContractScreenState extends State<RentalContractScreen> {
  final TextEditingController _codeController = TextEditingController();
  final List<Offset?> _signaturePoints = [];
  String? _erreurCode;

  bool get _canSign =>
      _signaturePoints.whereType<Offset>().length > 4 &&
      _codeController.text.trim().length == 6;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _texteContrat(Reservation r) =>
      'Contrat n° ${r.numero}\n\n'
      'Entre ${r.vehicule.loueur.nom} (${r.vehicule.loueur.type.libelle.toLowerCase()}), '
      'propriétaire, et ${r.clientNom}, locataire.\n\n'
      '1. Objet : location de « ${r.vehicule.nom} » '
      '(${r.vehicule.type.libelle.toLowerCase()}).\n'
      '2. Durée : ${dateLongue(r.jour)}, ${r.creneau.horaire}. Retour au '
      '${r.vehicule.adresseExacte}.\n'
      '3. Prix : ${r.prix} DT, payés en espèces à la remise.\n'
      '4. Caution : ${r.caution} DT en espèces, rendue au retour si l’état '
      'des lieux est identique.\n'
      '5. État des lieux : ${r.remise?.photos ?? 0} photos et 6 points '
      'vérifiés, joints au contrat.\n'
      '6. Le locataire roule casqué, respecte le code de la route et signale '
      'tout incident dans l’application.\n\n'
      'Le contrat signé est envoyé par email aux deux parties.';

  Future<void> _signer() async {
    final r = widget.reservation;
    if (_codeController.text.trim() != DonneesDemo.codeSms) {
      setState(() => _erreurCode = 'Code incorrect. Vérifiez le SMS reçu.');
      return;
    }
    try {
      final contrat = _store.signerContrat(
        r.id,
        emailClient: clientConnecte().email,
      );
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Colors.white,
          icon: const Icon(
            Icons.mark_email_read_outlined,
            color: Color(0xFF0B8A63),
            size: 36,
          ),
          title: Text('Contrat ${contrat.numero} signé'),
          content: Text(
            'Envoyé par email à :\n${contrat.envoyeA.join('\n')}',
            style: const TextStyle(height: 1.45),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: FilledButton.styleFrom(
                backgroundColor: PrototypeColors.ink,
              ),
              child: const Text('Démarrer la location'),
            ),
          ],
        ),
      );
      if (mounted) {
        context.pushReplacement(MarketplacePaths.active, extra: r);
      }
    } catch (erreur) {
      if (mounted) _afficherErreur(context, erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reservation;
    return _RentalPage(
      title: 'Contrat de location',
      subtitle: 'Remise · étape 2 sur 2',
      onBack: () => context.pop(),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrototypePrimaryButton(
            label: 'Signer et envoyer par email',
            icon: Icons.draw_outlined,
            onPressed: _canSign ? _signer : null,
          ),
          const SizedBox(height: 7),
          const Text(
            'Le contrat signé sera envoyé aux deux parties.',
            style: TextStyle(color: PrototypeColors.muted, fontSize: 11),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WhiteCard(
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'CONTRAT DE LOCATION',
                        style: TextStyle(
                          color: PrototypeColors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Text(
                      'N° ${r.numero}',
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const Divider(color: PrototypeColors.ink, thickness: 1.5),
                _ContractLine(
                  label: 'Propriétaire',
                  value: r.vehicule.loueur.nom,
                ),
                _ContractLine(label: 'Client', value: r.clientNom),
                _ContractLine(label: 'Véhicule', value: r.vehicule.nom),
                _ContractLine(
                  label: 'Créneau',
                  value: '${dateLongue(r.jour)} · ${r.creneau.horaire}',
                ),
                _ContractLine(
                  label: 'Montant',
                  value: '${r.prix} DT + caution ${r.caution} DT (espèces)',
                ),
                _ContractLine(
                  label: 'État des lieux',
                  value: '${r.remise?.photos ?? 0} photos · 6 points',
                  noBorder: true,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('Contrat complet'),
                        content: SingleChildScrollView(
                          child: Text(
                            _texteContrat(r),
                            style: const TextStyle(height: 1.45),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('J’ai lu'),
                          ),
                        ],
                      ),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 17),
                    label: const Text('Lire le contrat complet'),
                    style: TextButton.styleFrom(
                      foregroundColor: PrototypeColors.cyan,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(child: _SectionLabel('Signature de ${r.clientNom}')),
              TextButton(
                onPressed: () => setState(_signaturePoints.clear),
                child: const Text(
                  'Effacer',
                  style: TextStyle(color: PrototypeColors.cyan),
                ),
              ),
            ],
          ),
          GestureDetector(
            onPanStart: (details) =>
                setState(() => _signaturePoints.add(details.localPosition)),
            onPanUpdate: (details) =>
                setState(() => _signaturePoints.add(details.localPosition)),
            onPanEnd: (_) => setState(() => _signaturePoints.add(null)),
            child: Container(
              height: 104,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: PrototypeColors.line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CustomPaint(
                painter: _SignaturePainter(_signaturePoints),
                child: Center(
                  child: _signaturePoints.isEmpty
                      ? const Text(
                          'Signer ici',
                          style: TextStyle(color: PrototypeColors.muted),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          const _SectionLabel('Code de signature reçu par SMS'),
          const SizedBox(height: 8),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            onChanged: (_) => setState(() => _erreurCode = null),
            decoration: _fieldDecoration('Code à 6 chiffres').copyWith(
              errorText: _erreurCode,
              helperText: 'Mode démo : le code est ${DonneesDemo.codeSms}.',
            ),
          ),
          const SizedBox(height: 4),
          const _Notice(
            icon: Icons.shield_outlined,
            text:
                'La signature et le code confirment l’accord des deux parties.',
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ===========================================================================
// Location en cours
// ===========================================================================

class RentalInProgressScreen extends StatelessWidget {
  final Reservation reservation;

  const RentalInProgressScreen({super.key, required this.reservation});

  String _tempsRestant(Reservation r) {
    final fin = DateTime(
      r.jour.year,
      r.jour.month,
      r.jour.day,
      r.creneau.heureFin,
    );
    final reste = fin.difference(DateTime.now());
    if (reste.isNegative) return 'Retard';
    if (reste.inHours >= 24) return '${reste.inDays} j';
    final minutes = reste.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '${reste.inHours} h $minutes';
  }

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final loueur = r.vehicule.loueur;
    return _RentalPage(
      title: 'Location en cours',
      onBack: () => retourOu(context, '/home'),
      footer: PrototypePrimaryButton(
        label: 'J’ai rendu le véhicule',
        onPressed: r.statut == StatutReservation.enCours
            ? () => context.push(MarketplacePaths.rentalReturn, extra: r)
            : null,
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF174061), PrototypeColors.ink],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    StatutBadge(statut: r.statut),
                    const Spacer(),
                    Text(
                      r.numero,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: PrototypeColors.green.withValues(alpha: .75),
                      width: 8,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _tempsRestant(r),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Text(
                        'avant le retour',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '${r.vehicule.nom} · à rendre avant ${r.creneau.heureFin} h',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _WhiteCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.location_on_outlined,
                color: PrototypeColors.cyan,
              ),
              title: const Text(
                'Lieu de retour',
                style: TextStyle(color: PrototypeColors.muted, fontSize: 12),
              ),
              subtitle: Text(
                '${loueur.nom} · ${r.vehicule.adresseExacte}',
                style: const TextStyle(
                  color: PrototypeColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (r.contrat != null)
            _WhiteCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    color: Color(0xFF0B8A63),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Contrat envoyé par email',
                          style: TextStyle(
                            color: PrototypeColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${r.contrat!.envoyeA.join(' et ')} · ${_heure(r.contrat!.signeLe)}',
                          style: const TextStyle(
                            color: PrototypeColors.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _afficherInfo(
                    context,
                    loueur.telephone.isEmpty
                        ? 'Numéro du loueur indisponible.'
                        : 'Appeler ${loueur.nom} : ${loueur.telephone}',
                  ),
                  icon: const Icon(Icons.phone_outlined),
                  label: Text(
                    'Appeler',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Signaler un problème'),
                      content: Text(
                        'Appelez ${loueur.nom} au ${loueur.telephone}. '
                        'Gardez les photos de l’état des lieux : elles servent '
                        'de preuve en cas de litige.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Fermer'),
                        ),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('Signaler'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ===========================================================================
// Retour et notation
// ===========================================================================

class RentalReturnScreen extends StatefulWidget {
  final Reservation reservation;

  const RentalReturnScreen({super.key, required this.reservation});

  @override
  State<RentalReturnScreen> createState() => _RentalReturnScreenState();
}

class _RentalReturnScreenState extends State<RentalReturnScreen> {
  int _rating = 5;
  final Set<String> _selectedTags = {};
  static const tags = [
    'Ponctuel',
    'Véhicule propre',
    'Bon contact',
    'Conseils utiles',
  ];

  void _envoyer() {
    try {
      _store.terminer(widget.reservation.id, note: _rating);
      _afficherInfo(context, 'Merci ! Location terminée, caution rendue.');
      context.go(MarketplacePaths.reservations);
    } catch (erreur) {
      _afficherErreur(context, erreur);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reservation;
    final loueur = r.vehicule.loueur.nom;
    final remise = r.remise?.date;
    final maintenant = DateTime.now();
    return _RentalPage(
      title: 'Retour et notation',
      subtitle: '${dateLongue(maintenant)} · ${_heure(maintenant)}',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Envoyer ma note',
        onPressed: _envoyer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Remise ↔ retour'),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _ComparePhoto(
                  title: 'Avant',
                  firstTime: remise == null ? '--:--' : _heure(remise),
                  secondTime: _heure(maintenant),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ComparePhoto(
                  title: 'Côté gauche',
                  firstTime: remise == null ? '--:--' : _heure(remise),
                  secondTime: _heure(maintenant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _WhiteCard(
            child: Row(
              children: [
                const Icon(Icons.payments_outlined, color: PrototypeColors.ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Caution de ${r.caution} DT rendue',
                        style: const TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'À confirmer avec $loueur',
                        style: const TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: Color(0xFF14B87A)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Comment s’est passée la location avec $loueur ?',
            style: const TextStyle(
              color: PrototypeColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: List.generate(5, (index) {
              final selected = index < _rating;
              return IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: '${index + 1} sur 5',
                onPressed: () => setState(() => _rating = index + 1),
                icon: Icon(
                  selected ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: selected ? PrototypeColors.gold : PrototypeColors.line,
                  size: 34,
                ),
              );
            }),
          ),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: tags.map((tag) {
              final selected = _selectedTags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: selected,
                onSelected: (value) => setState(() {
                  if (value) {
                    _selectedTags.add(tag);
                  } else {
                    _selectedTags.remove(tag);
                  }
                }),
                selectedColor: PrototypeColors.soft,
                checkmarkColor: const Color(0xFF0B8A63),
                side: BorderSide(
                  color: selected ? PrototypeColors.soft : PrototypeColors.line,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            maxLines: 3,
            decoration: _fieldDecoration('Ajouter un commentaire (facultatif)'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ===========================================================================
// Publier une annonce (espace loueur)
// ===========================================================================

class PublishListingScreen extends StatefulWidget {
  const PublishListingScreen({super.key});

  @override
  State<PublishListingScreen> createState() => _PublishListingScreenState();
}

class _PublishListingScreenState extends State<PublishListingScreen> {
  final _modele = TextEditingController();
  final _demi = TextEditingController(text: '${TarifsDemo.demiJournee}');
  final _journee = TextEditingController(text: '${TarifsDemo.journee}');
  final _caution = TextEditingController(text: '${TarifsDemo.caution}');
  final _quartier = TextEditingController(text: 'En Nekhilet, Ariana');
  TypeVehicule _type = TypeVehicule.trottinette;
  final Set<int> _jours = {1, 2, 3, 4, 5};

  @override
  void dispose() {
    for (final c in [_modele, _demi, _journee, _caution, _quartier]) {
      c.dispose();
    }
    super.dispose();
  }

  void _publier() {
    try {
      final vehicule = _store.publier(
        nom: _modele.text,
        type: _type,
        prixDemiJournee: int.tryParse(_demi.text.trim()) ?? 0,
        prixJournee: int.tryParse(_journee.text.trim()) ?? 0,
        caution: int.tryParse(_caution.text.trim()) ?? -1,
        quartier: _quartier.text.trim().isEmpty
            ? 'Ariana'
            : _quartier.text.trim(),
        joursDisponibles: Set.of(_jours),
        loueur: _store.monUid.isEmpty
            ? null
            : Loueur(
                id: _store.monUid,
                nom: clientConnecte().nom,
                type: TypeLoueur.particulier,
                telephone: clientConnecte().telephone,
              ),
      );
      _afficherInfo(context, '« ${vehicule.nom} » est publiée.');
      context.go(MarketplacePaths.owner);
    } catch (erreur) {
      _afficherErreur(context, erreur);
    }
  }

  Widget _champPrix(String label, TextEditingController controller) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: PrototypeColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: _fieldDecoration('0').copyWith(suffixText: 'DT'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    const lettres = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return _RentalPage(
      title: 'Nouvelle annonce',
      onBack: () => context.pop(),
      footer: PrototypePrimaryButton(
        label: 'Publier l’annonce',
        onPressed: _modele.text.trim().isNotEmpty ? _publier : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: PrototypeColors.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                for (final type in TypeVehicule.values)
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _type = type),
                      child: _ModeChip(
                        label: type.libelle,
                        selected: _type == type,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: PrototypeScooterArt(
              size: 110,
              bicycle: _type == TypeVehicule.velo,
            ),
          ),
          const SizedBox(height: 12),
          const _SectionLabel('Modèle'),
          const SizedBox(height: 6),
          TextField(
            controller: _modele,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration('Ex. : Segway-Ninebot E2'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _champPrix('Demi-journée', _demi),
              const SizedBox(width: 8),
              _champPrix('Journée', _journee),
              const SizedBox(width: 8),
              _champPrix('Caution', _caution),
            ],
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Quartier de prise et de retour'),
          const SizedBox(height: 6),
          TextField(
            controller: _quartier,
            decoration: _fieldDecoration('Quartier').copyWith(
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: PrototypeColors.cyan,
              ),
              helperText: 'L’adresse exacte est partagée après acceptation.',
            ),
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Jours disponibles'),
          const SizedBox(height: 7),
          Row(
            children: List.generate(7, (index) {
              final jour = index + 1;
              final selected = _jours.contains(jour);
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 6 ? 0 : 5),
                  child: InkWell(
                    onTap: () => setState(() {
                      if (selected) {
                        _jours.remove(jour);
                      } else {
                        _jours.add(jour);
                      }
                    }),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected ? PrototypeColors.ink : Colors.white,
                        border: Border.all(
                          color: selected
                              ? PrototypeColors.ink
                              : PrototypeColors.line,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Center(
                        child: Text(
                          lettres[index],
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : PrototypeColors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class MarketplaceAdminScreen extends StatelessWidget {
  const MarketplaceAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _RentalPage(
      title: 'Espace admin',
      onBack: () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: _KpiCard(value: '3', label: 'comptes à vérifier'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _KpiCard(value: '1', label: 'litige ouvert', hot: true),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _KpiCard(value: '27', label: 'locations cette semaine'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Litige · EK-2026-0398'),
          const SizedBox(height: 8),
          _WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rayure sur le garde-boue arrière',
                  style: TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Signalé par Mehdi T. · client : Ines K.',
                  style: TextStyle(color: PrototypeColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 13),
                const Row(
                  children: [
                    Expanded(
                      child: _EvidenceCard(label: 'REMISE', time: '09:12'),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: _EvidenceCard(label: 'RETOUR', time: '17:40'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Le dossier a été transmis pour examen.'),
                      ),
                    ),
                    icon: const Icon(Icons.balance_outlined),
                    label: const Text('Transmettre à l’huissier'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Comptes à vérifier'),
          const SizedBox(height: 8),
          const _AccountRow(
            initial: 'Y',
            name: 'Youssef A.',
            cin: 'CIN 1•••••87',
          ),
          const SizedBox(height: 8),
          const _AccountRow(
            initial: 'N',
            name: 'Nadia H.',
            cin: 'CIN 0•••••12',
          ),
        ],
      ),
    );
  }
}

class _RentalPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;
  final Widget? trailing;

  const _RentalPage({
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PrototypeColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PrototypeTopBar(
              title: title,
              subtitle: subtitle,
              onBack: onBack,
              trailing: trailing,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: child,
              ),
            ),
            if (footer != null)
              Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                decoration: const BoxDecoration(
                  color: PrototypeColors.background,
                  border: Border(top: BorderSide(color: PrototypeColors.line)),
                ),
                child: footer!,
              ),
          ],
        ),
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _WhiteCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: PrototypeColors.card,
        border: Border.all(color: PrototypeColors.line.withValues(alpha: .8)),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0D1626),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PrototypeColors.softBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: PrototypeColors.cyan),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SpecCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PrototypeColors.line),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: PrototypeColors.cyan),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PrototypeColors.muted, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final String label;
  final String price;
  final bool muted;

  const _PriceCard({
    required this.label,
    required this.price,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
        decoration: BoxDecoration(
          color: muted ? const Color(0xFFFFF8E8) : Colors.white,
          border: Border.all(
            color: muted ? const Color(0xFFF6E5C5) : PrototypeColors.line,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: PrototypeColors.muted, fontSize: 9),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: PrototypeColors.ink,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _SlotOption extends StatelessWidget {
  final String title;
  final String time;
  final String price;
  final IconData icon;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  const _SlotOption({
    required this.title,
    required this.time,
    required this.price,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? .5 : 1,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected ? PrototypeColors.soft : Colors.white,
            border: Border.all(
              color: selected ? PrototypeColors.green : PrototypeColors.line,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(icon, color: PrototypeColors.cyan, size: 23),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: PrototypeColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      disabled ? 'Déjà réservé' : time,
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (!disabled)
                Text(
                  price,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              if (!disabled) ...[
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected
                      ? const Color(0xFF14B87A)
                      : PrototypeColors.line,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const _PriceLine({
    required this.label,
    required this.value,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: PrototypeColors.ink,
      fontSize: strong ? 14 : 12,
      fontWeight: strong ? FontWeight.w800 : FontWeight.w500,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  final Reservation reservation;

  const _Timeline({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final s = r.statut;
    final refusee = s == StatutReservation.refusee;
    final annulee = s == StatutReservation.annulee;
    final accepteeOuPlus = s == StatutReservation.acceptee ||
        s == StatutReservation.enCours ||
        s == StatutReservation.terminee;
    final loueur = r.vehicule.loueur.nom;
    // (titre, détail, fait, en cours)
    final items = <(String, String, bool, bool)>[
      ('Demande envoyée', 'Le ${dateLongue(r.creeLe)} à ${_heure(r.creeLe)}', true, false),
      (
        refusee ? 'Refusée par $loueur' : 'Acceptation par $loueur',
        refusee
            ? (r.motifRefus ?? '')
            : annulee
            ? 'Annulée par le client'
            : accepteeOuPlus
            ? 'Adresse partagée'
            : 'En attente…',
        accepteeOuPlus,
        s == StatutReservation.enAttente,
      ),
      (
        'Remise et état des lieux',
        '${dateLongue(r.jour)} · ${r.creneau.heureDebut} h',
        r.remise != null,
        s == StatutReservation.acceptee && r.remise == null,
      ),
      (
        'Signature du contrat',
        r.contrat == null ? 'Code SMS + signature' : 'Envoyé par email aux deux parties',
        r.contrat != null,
        s == StatutReservation.acceptee && r.remise != null,
      ),
      (
        'Retour et notation',
        r.note == null ? 'Avant ${r.creneau.heureFin} h, au même endroit' : 'Note : ${r.note}/5',
        s == StatutReservation.terminee,
        s == StatutReservation.enCours,
      ),
    ];

    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 25,
                child: Column(
                  children: [
                    Container(
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        color: item.$3 ? const Color(0xFF14B87A) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: item.$3
                              ? const Color(0xFF14B87A)
                              : item.$4
                              ? PrototypeColors.cyan
                              : PrototypeColors.line,
                          width: 2,
                        ),
                      ),
                      child: item.$3
                          ? const Icon(Icons.check, color: Colors.white, size: 15)
                          : item.$4
                          ? const Icon(
                              Icons.circle,
                              color: PrototypeColors.cyan,
                              size: 9,
                            )
                          : null,
                    ),
                    if (index < items.length - 1)
                      Container(
                        width: 2,
                        height: 33,
                        color: item.$3
                            ? const Color(0xFF14B87A)
                            : PrototypeColors.line,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: TextStyle(
                          color: item.$3 || item.$4
                              ? PrototypeColors.ink
                              : PrototypeColors.muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$2,
                        style: const TextStyle(
                          color: PrototypeColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _VehicleListTile extends StatelessWidget {
  final Vehicule vehicule;

  /// Jour (0 = aujourd'hui … 6) → statut de la réservation ce jour-là.
  final Map<int, StatutReservation> occupation;

  const _VehicleListTile({required this.vehicule, required this.occupation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: PrototypeColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          PrototypeScooterArt(
            size: 54,
            bicycle: vehicule.type == TypeVehicule.velo,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicule.nom,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${vehicule.loueur.nom} · 7 prochains jours',
                  style: const TextStyle(
                    color: PrototypeColors.muted,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: List.generate(7, (index) {
                    final statut = occupation[index];
                    final couleur = statut == null
                        ? PrototypeColors.line
                        : statut == StatutReservation.enAttente
                        ? PrototypeColors.gold
                        : const Color(0xFF0FA57A);
                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: couleur,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const PrototypeBadge(
            label: 'Publiée',
            icon: Icons.check_circle_outline,
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _ModeChip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 39,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? PrototypeColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : PrototypeColors.muted,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RequestLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RequestLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, color: PrototypeColors.muted, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: PrototypeColors.ink, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(color: PrototypeColors.muted, fontSize: 10),
      ),
    ],
  );
}

class _ContractLine extends StatelessWidget {
  final String label;
  final String value;
  final bool noBorder;

  const _ContractLine({
    required this.label,
    required this.value,
    this.noBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: noBorder
            ? null
            : const Border(
                bottom: BorderSide(
                  color: PrototypeColors.line,
                  style: BorderStyle.solid,
                ),
              ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: PrototypeColors.muted,
                fontSize: 11,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;

  const _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = PrototypeColors.ink
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var index = 0; index < points.length - 1; index++) {
      final start = points[index];
      final end = points[index + 1];
      if (start != null && end != null) {
        canvas.drawLine(start, end, paint);
      }
    }
    final baseline = Paint()
      ..color = PrototypeColors.line
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(12, size.height - 14),
      Offset(size.width - 12, size.height - 14),
      baseline,
    );
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) =>
      oldDelegate.points != points;
}

class _StepProgress extends StatelessWidget {
  final int current;
  final int total;
  final String label;

  const _StepProgress({
    required this.current,
    required this.total,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(
          total,
          (index) => Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index == total - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: index < current
                    ? PrototypeColors.green
                    : PrototypeColors.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(color: PrototypeColors.muted, fontSize: 11),
        ),
      ],
    );
  }
}

class _ComparePhoto extends StatelessWidget {
  final String title;
  final String firstTime;
  final String secondTime;

  const _ComparePhoto({
    required this.title,
    required this.firstTime,
    required this.secondTime,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _MiniEvidence(time: firstTime)),
            const SizedBox(width: 4),
            Expanded(child: _MiniEvidence(time: secondTime)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            color: PrototypeColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MiniEvidence extends StatelessWidget {
  final String time;

  const _MiniEvidence({required this.time});

  @override
  Widget build(BuildContext context) => Container(
    height: 78,
    decoration: BoxDecoration(
      color: PrototypeColors.softBlue,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Stack(
      children: [
        const Center(child: PrototypeScooterArt(size: 50)),
        Positioned(
          left: 4,
          top: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: PrototypeColors.ink.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              time,
              style: const TextStyle(color: Colors.white, fontSize: 8),
            ),
          ),
        ),
      ],
    ),
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  final String label;
  final IconData icon;

  const _PhotoPlaceholder({
    required this.label,
    this.icon = Icons.add_photo_alternate_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final isCover = label == 'Couverture';
    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: isCover ? PrototypeColors.softBlue : Colors.white,
        border: isCover
            ? null
            : Border.all(color: PrototypeColors.line, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCover ? icon : Icons.add_photo_alternate_outlined,
            size: isCover ? 32 : 21,
            color: isCover ? PrototypeColors.ink : PrototypeColors.muted,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: PrototypeColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledValueField extends StatelessWidget {
  final String label;
  final String value;
  final String suffix;

  const _LabeledValueField({
    required this.label,
    required this.value,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: PrototypeColors.muted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: PrototypeColors.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                suffix,
                style: const TextStyle(
                  color: PrototypeColors.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String value;
  final String label;
  final bool hot;

  const _KpiCard({required this.value, required this.label, this.hot = false});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 88),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: hot ? const Color(0xFFFFF1EF) : Colors.white,
      border: Border.all(
        color: hot ? const Color(0xFFFFD4CF) : PrototypeColors.line,
      ),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            color: hot ? PrototypeColors.coral : PrototypeColors.ink,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: PrototypeColors.muted,
            fontSize: 10,
            height: 1.2,
          ),
        ),
      ],
    ),
  );
}

class _EvidenceCard extends StatelessWidget {
  final String label;
  final String time;

  const _EvidenceCard({required this.label, required this.time});

  @override
  Widget build(BuildContext context) => Container(
    height: 102,
    decoration: BoxDecoration(
      color: PrototypeColors.softBlue,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Stack(
      children: [
        const Center(child: PrototypeScooterArt(size: 72)),
        Positioned(
          left: 5,
          top: 5,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: PrototypeColors.ink.withValues(alpha: .72),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              '$label · $time',
              style: const TextStyle(color: Colors.white, fontSize: 8),
            ),
          ),
        ),
      ],
    ),
  );
}

class _AccountRow extends StatelessWidget {
  final String initial;
  final String name;
  final String cin;

  const _AccountRow({
    required this.initial,
    required this.name,
    required this.cin,
  });

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: PrototypeColors.softBlue,
            child: Text(
              initial,
              style: const TextStyle(
                color: PrototypeColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: PrototypeColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$cin · téléphone vérifié',
                  style: const TextStyle(
                    color: PrototypeColors.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.close, color: PrototypeColors.coral),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.check, color: Color(0xFF0B8A63)),
          ),
        ],
      ),
    );
  }
}

InputDecoration _fieldDecoration(String hint) => InputDecoration(
  hintText: hint,
  counterText: '',
  filled: true,
  fillColor: Colors.white,
  hintStyle: const TextStyle(color: PrototypeColors.muted, fontSize: 13),
  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: PrototypeColors.line),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: PrototypeColors.cyan, width: 1.5),
  ),
);
