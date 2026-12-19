// Publier une annonce (espace loueur).
part of '../marketplace_flow_screens.dart';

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
