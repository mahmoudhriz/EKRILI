// Espace loueur : accepter ou refuser, remises à venir (séquence 3).
part of '../marketplace_flow_screens.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  Future<void> _refuser(BuildContext context, Reservation r) async {
    final motif = await showDialog<String>(
      context: context,
      builder: (_) => _MotifRefusDialog(reservation: r),
    );
    if (motif == null || !context.mounted) return;
    try {
      await _store.refuserEnLigne(r.id, motif);
      if (!context.mounted) return;
      _afficherInfo(context, 'Demande refusée. ${r.clientNom} est prévenu(e).');
    } catch (erreur) {
      if (context.mounted) _afficherErreur(context, erreur);
    }
  }

  Future<void> _accepter(BuildContext context, Reservation r) async {
    try {
      await _store.accepterEnLigne(r.id);
      if (!context.mounted) return;
      _afficherInfo(
        context,
        'Demande acceptée. ${r.clientNom} reçoit l’adresse de prise.',
      );
    } catch (erreur) {
      if (context.mounted) _afficherErreur(context, erreur);
    }
  }

  Future<void> _retirer(BuildContext context, Vehicule v) async {
    final ok = await _confirmer(
      context,
      titre: 'Retirer « ${v.nom} » ?',
      texte:
          'L’annonce disparaît de la carte. Les réservations déjà acceptées '
          'restent valables.',
      action: 'Retirer',
      annuler: 'Garder',
    );
    if (!ok || !context.mounted) return;
    try {
      await _store.retirerAnnonce(v.id);
      if (context.mounted) _afficherInfo(context, 'Annonce retirée.');
    } catch (erreur) {
      if (context.mounted) _afficherErreur(context, erreur);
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
            .where((v) => _store.gereLoueur(v.loueur) && !_store.estRetiree(v))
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
                                ? 'Remise et contrat'
                                : 'Clôturer',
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
                if (_store.estMonAnnonce(v))
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _retirer(context, v),
                      icon: const Icon(Icons.visibility_off_outlined, size: 16),
                      label: const Text('Retirer l’annonce'),
                      style: TextButton.styleFrom(
                        foregroundColor: PrototypeColors.coral,
                      ),
                    ),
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
