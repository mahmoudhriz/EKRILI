import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// « Mes réservations » : toutes les demandes du client avec leur statut.
class MesReservationsScreen extends StatelessWidget {
  const MesReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MarketplaceStore.instance;
    return Scaffold(
      backgroundColor: PrototypeColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final reservations = store.reservations;
            return Column(
              children: [
                PrototypeTopBar(
                  title: 'Mes réservations',
                  subtitle: reservations.isEmpty
                      ? null
                      : '${reservations.length} demande(s)',
                  onBack: () => retourOu(context, '/home'),
                  trailing: PrototypeRoundIconButton(
                    icon: Icons.storefront_outlined,
                    onPressed: () => context.push(MarketplacePaths.owner),
                  ),
                ),
                Expanded(
                  child: reservations.isEmpty
                      ? _Vide(onExplorer: () => context.go('/home'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                          itemCount: reservations.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) => _CarteReservation(
                            reservation: reservations[index],
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CarteReservation extends StatelessWidget {
  final Reservation reservation;

  const _CarteReservation({required this.reservation});

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final detail = switch (r.statut) {
      StatutReservation.refusee => 'Motif : ${r.motifRefus ?? 'non précisé'}',
      StatutReservation.acceptee => r.vehicule.adresseExacte,
      StatutReservation.enCours => 'À rendre avant ${r.creneau.heureFin} h',
      StatutReservation.terminee => 'Note donnée : ${r.note ?? '-'}/5',
      StatutReservation.annulee => 'Créneau libéré',
      StatutReservation.enAttente =>
        'En attente de ${r.vehicule.loueur.nom}',
    };
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => context.push(
          r.statut == StatutReservation.enCours
              ? MarketplacePaths.active
              : MarketplacePaths.bookingSent,
          extra: r,
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              PrototypeScooterArt(
                size: 54,
                bicycle: r.vehicule.type == TypeVehicule.velo,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.vehicule.nom,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: PrototypeColors.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        StatutBadge(statut: r.statut),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dateLongue(r.jour)} · ${r.creneau.libelle} · ${r.totalEspeces} DT',
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: couleurStatut(r.statut),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: PrototypeColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Vide extends StatelessWidget {
  final VoidCallback onExplorer;

  const _Vide({required this.onExplorer});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.calendar_month_outlined,
            size: 46,
            color: PrototypeColors.muted,
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucune réservation pour l’instant',
            style: TextStyle(
              color: PrototypeColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choisissez un véhicule sur la carte, puis un créneau.',
            textAlign: TextAlign.center,
            style: TextStyle(color: PrototypeColors.muted),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onExplorer,
            style: FilledButton.styleFrom(backgroundColor: PrototypeColors.ink),
            icon: const Icon(Icons.explore_outlined),
            label: const Text('Explorer'),
          ),
        ],
      ),
    ),
  );
}

/// Messages reçus dans l'application (acceptation, refus, nouvelle demande…).
Future<void> afficherMessages(BuildContext context) {
  MarketplaceStore.instance.marquerMessagesLus();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: PrototypeColors.background,
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height * .7,
      ),
      child: ListenableBuilder(
        listenable: MarketplaceStore.instance,
        builder: (context, _) {
          final messages = MarketplaceStore.instance.messages;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(
                  'Messages',
                  style: TextStyle(
                    color: PrototypeColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (messages.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 40),
                  child: Text(
                    'Aucun message. Vous serez prévenu ici dès qu’un loueur répond à votre demande.',
                    style: TextStyle(color: PrototypeColors.muted, height: 1.4),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: messages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final m = messages[index];
                      final pourLoueur = m.destinataire == 'loueur';
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: PrototypeColors.line),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              pourLoueur
                                  ? Icons.storefront_outlined
                                  : Icons.person_outline_rounded,
                              color: pourLoueur
                                  ? const Color(0xFF6B4FD8)
                                  : PrototypeColors.cyan,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${pourLoueur ? 'Loueur' : 'Client'} · ${m.titre}',
                                    style: const TextStyle(
                                      color: PrototypeColors.ink,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    m.texte,
                                    style: const TextStyle(
                                      color: PrototypeColors.muted,
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
