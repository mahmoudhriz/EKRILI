// Suivi d’une demande côté client (séquences 2 et 3).
part of '../marketplace_flow_screens.dart';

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
      await _store.annulerEnLigne(reservation.id);
      if (!context.mounted) return;
      _afficherInfo(context, 'Réservation annulée.');
    } catch (erreur) {
      if (context.mounted) _afficherErreur(context, erreur);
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
              // Raccourci de démonstration : seulement pour les véhicules de
              // démo, que tout compte peut gérer. Pour une vraie annonce, le
              // client n'a pas accès à l'espace du loueur.
              if (r.statut == StatutReservation.enAttente &&
                  MarketplaceStore.loueursDemo.contains(r.vehicule.loueur.id))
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
              // Contrat : projet dès l'acceptation, signé après la remise.
              if (r.statut == StatutReservation.acceptee ||
                  r.statut == StatutReservation.enCours ||
                  r.statut == StatutReservation.terminee)
                TextButton.icon(
                  onPressed: () => afficherContrat(context, r),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: Text(
                    r.contrat == null
                        ? 'Voir le projet de contrat'
                        : 'Voir le contrat signé',
                  ),
                ),
              if (r.statut == StatutReservation.enCours)
                PrototypePrimaryButton(
                  label: 'Ouvrir la location en cours',
                  icon: Icons.electric_scooter,
                  onPressed: () =>
                      context.push(MarketplacePaths.active, extra: r),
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
