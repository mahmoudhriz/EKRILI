// Location en cours, retour au loueur.
part of '../marketplace_flow_screens.dart';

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

  /// Ouvre le composeur du téléphone avec le numéro du loueur (avant : le
  /// bouton affichait seulement le numéro).
  Future<void> _appeler(BuildContext context, Loueur loueur) async {
    if (loueur.telephone.isEmpty) {
      _afficherInfo(context, 'Numéro du loueur indisponible.');
      return;
    }
    final numero = loueur.telephone.replaceAll(RegExp(r'[^0-9+]'), '');
    final ouvert = await launchUrl(Uri(scheme: 'tel', path: numero));
    if (!ouvert && context.mounted) {
      _afficherInfo(context, 'Appelez ${loueur.nom} : ${loueur.telephone}');
    }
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
                  const Icon(Icons.verified_outlined, color: Color(0xFF0B8A63)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Contrat signé',
                          style: TextStyle(
                            color: PrototypeColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'N° ${r.contrat!.numero} · ${_heure(r.contrat!.signeLe)}',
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
                  onPressed: () => _appeler(context, loueur),
                  icon: const Icon(Icons.phone_outlined),
                  label: Text('Appeler', overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _SignalementDialog(reservation: r),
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

/// Signaler un problème pendant la location : le signalement est enregistré
/// (collection Firestore `signalements`) et le loueur est prévenu.
class _SignalementDialog extends StatefulWidget {
  final Reservation reservation;

  const _SignalementDialog({required this.reservation});

  @override
  State<_SignalementDialog> createState() => _SignalementDialogState();
}

class _SignalementDialogState extends State<_SignalementDialog> {
  static const _types = [
    'Panne ou batterie vide',
    'Crevaison',
    'Accident',
    'Vol ou perte',
    'Autre',
  ];
  String _type = _types.first;
  final _description = TextEditingController();
  bool _envoi = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    setState(() => _envoi = true);
    try {
      await _store.signalerProbleme(
        widget.reservation.id,
        type: _type,
        description: _description.text,
      );
      if (!mounted) return;
      Navigator.pop(context);
      _afficherInfo(
        context,
        'Signalement envoyé au loueur (${widget.reservation.vehicule.loueur.nom})',
      );
    } catch (erreur) {
      if (mounted) {
        setState(() => _envoi = false);
        _afficherErreur(context, erreur);
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.white,
    title: const Text('Signaler un problème'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in _types)
                ChoiceChip(
                  label: Text(t),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            maxLines: 3,
            decoration: _fieldDecoration('Que s’est-il passé ? Où êtes-vous ?'),
          ),
          const SizedBox(height: 8),
          const Text(
            'En cas d’accident, appelez d’abord les secours (190 / 197).',
            style: TextStyle(color: PrototypeColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _envoi ? null : () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: _envoi ? null : _envoyer,
        style: FilledButton.styleFrom(backgroundColor: PrototypeColors.ink),
        child: Text(_envoi ? 'Envoi…' : 'Envoyer'),
      ),
    ],
  );
}
