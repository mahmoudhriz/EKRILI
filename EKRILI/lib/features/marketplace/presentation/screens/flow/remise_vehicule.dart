// Remise du véhicule : photos et check-list (séquence 4).
part of '../marketplace_flow_screens.dart';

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

  bool _envoi = false;

  Future<void> _continuer() async {
    final r = widget.reservation;
    if (_envoi) return;
    setState(() => _envoi = true);
    try {
      await _store.enregistrerRemiseEnLigne(
        r.id,
        EtatDesLieux(
          photos: _photos.length,
          cinVerifiee: _checks[3],
          especesRecues: _checks[5],
          date: DateTime.now(),
        ),
      );
      if (mounted) context.push(MarketplacePaths.contract, extra: r);
    } catch (erreur) {
      if (mounted) _afficherErreur(context, erreur);
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.reservation;
    final labels = [
      'Freins avant et arrière',
      'Éclairage et klaxon',
      'Batterie chargée et vérifiée',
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
            label: _envoi ? 'Enregistrement…' : 'Continuer vers le contrat',
            onPressed: _complete && !_envoi ? _continuer : null,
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
          const _SectionLabel('État des 4 faces du véhicule'),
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
                            : Icons.fact_check_outlined,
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
                        prise != null
                            ? 'Vérifiée à ${_heure(prise)}'
                            : 'Toucher une fois vérifiée',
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
                'Photographiez chaque face avec votre téléphone : ces photos '
                'servent de preuve en cas de litige. L’heure de chaque '
                'vérification est inscrite au contrat.',
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
