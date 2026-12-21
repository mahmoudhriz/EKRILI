import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/demo/donnees_demo.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/marketplace/domain/tarifs_demo.dart';
import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

part 'flow/fiche_vehicule.dart';
part 'flow/reservation_creneau.dart';
part 'flow/suivi_demande.dart';
part 'flow/espace_loueur.dart';
part 'flow/remise_vehicule.dart';
part 'flow/contrat_location.dart';
part 'flow/location_en_cours.dart';
part 'flow/retour_notation.dart';
part 'flow/publier_annonce.dart';
part 'flow/widgets_communs.dart';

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
