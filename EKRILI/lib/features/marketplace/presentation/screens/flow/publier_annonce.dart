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
  final _quartier = TextEditingController();
  final _adresse = TextEditingController();
  TypeVehicule _type = TypeVehicule.trottinette;
  TypeLoueur _typeLoueur = TypeLoueur.particulier;
  final Set<int> _jours = {1, 2, 3, 4, 5};
  bool _envoi = false;

  @override
  void dispose() {
    for (final c in [_modele, _demi, _journee, _caution, _quartier, _adresse]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _pret =>
      _modele.text.trim().isNotEmpty &&
      _quartier.text.trim().isNotEmpty &&
      _adresse.text.trim().isNotEmpty;

  /// Position actuelle du loueur : l'annonce est placée là sur la carte.
  /// `null` si le GPS est refusé ou ne répond pas (centre de Tunis).
  Future<Position?> _positionActuelle() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 8),
      );
    } catch (_) {
      return Geolocator.getLastKnownPosition().catchError((_) => null);
    }
  }

  Future<void> _publier() async {
    if (_envoi) return;
    setState(() => _envoi = true);
    try {
      final position = await _positionActuelle();
      final vehicule = _store.publier(
        nom: _modele.text,
        type: _type,
        prixDemiJournee: int.tryParse(_demi.text.trim()) ?? 0,
        prixJournee: int.tryParse(_journee.text.trim()) ?? 0,
        caution: int.tryParse(_caution.text.trim()) ?? -1,
        quartier: _quartier.text.trim(),
        adresseExacte: _adresse.text.trim(),
        latitude: position?.latitude,
        longitude: position?.longitude,
        joursDisponibles: Set.of(_jours),
        loueur: _store.monUid.isEmpty
            ? null
            : Loueur(
                id: _store.monUid,
                nom: clientConnecte().nom,
                type: _typeLoueur,
                telephone: clientConnecte().telephone,
              ),
      );
      await _store.envoyerAnnonce(vehicule);
      if (!mounted) return;
      _afficherInfo(
        context,
        position == null
            ? '« ${vehicule.nom} » est publiée (position GPS indisponible : '
                  'placée au centre de Tunis).'
            : '« ${vehicule.nom} » est publiée à votre position actuelle.',
      );
      context.go(MarketplacePaths.owner);
    } catch (erreur) {
      if (mounted) _afficherErreur(context, erreur);
    } finally {
      if (mounted) setState(() => _envoi = false);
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
        label: _envoi ? 'Publication…' : 'Publier l’annonce',
        onPressed: _pret && !_envoi ? _publier : null,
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
          const _SectionLabel('Vous louez en tant que'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: PrototypeColors.line),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                for (final type in TypeLoueur.values)
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _typeLoueur = type),
                      child: _ModeChip(
                        label: type.libelle,
                        selected: _typeLoueur == type,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _SectionLabel('Quartier de prise et de retour'),
          const SizedBox(height: 6),
          TextField(
            controller: _quartier,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration('Ex. : Ennasr 2, Ariana').copyWith(
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: PrototypeColors.cyan,
              ),
              helperText: 'Visible par tous les clients.',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _adresse,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration('Ex. : 14 rue de Rome').copyWith(
              prefixIcon: const Icon(
                Icons.home_outlined,
                color: PrototypeColors.cyan,
              ),
              helperText:
                  'Adresse exacte, envoyée au client après acceptation. '
                  'L’annonce est placée à votre position GPS actuelle.',
              helperMaxLines: 2,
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
