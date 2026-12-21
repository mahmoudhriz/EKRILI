// Retour du véhicule et notation.
part of '../marketplace_flow_screens.dart';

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

  bool _envoi = false;

  Future<void> _envoyer() async {
    if (_envoi) return;
    final r = widget.reservation;
    final ok = await _confirmer(
      context,
      titre: 'Clôturer la location ?',
      texte:
          'Vous confirmez avoir rendu ${r.vehicule.nom} à '
          '${r.vehicule.loueur.nom} et récupéré votre caution de '
          '${r.caution} DT.\n\nVotre note : $_rating/5.',
      action: 'Confirmer et clôturer',
      annuler: 'Revenir',
    );
    if (!ok || !mounted) return;
    setState(() => _envoi = true);
    try {
      await _store.terminerEnLigne(widget.reservation.id, note: _rating);
      if (!mounted) return;
      _afficherInfo(context, 'Merci ! Location terminée, caution rendue.');
      context.go(MarketplacePaths.reservations);
    } catch (erreur) {
      if (mounted) _afficherErreur(context, erreur);
    } finally {
      if (mounted) setState(() => _envoi = false);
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
        label: _envoi ? 'Envoi…' : 'Noter et clôturer la location',
        onPressed: _envoi ? null : _envoyer,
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
