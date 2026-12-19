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
