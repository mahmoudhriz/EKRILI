// Fiche d’un véhicule (cas « Consulter une annonce »).
part of '../marketplace_flow_screens.dart';

class ListingDetailScreen extends StatelessWidget {
  final Vehicule vehicule;

  const ListingDetailScreen({super.key, required this.vehicule});

  @override
  Widget build(BuildContext context) {
    final loueur = vehicule.loueur;
    return _RentalPage(
      title: 'Détail de l’annonce',
      onBack: () => context.pop(),
      footer: _store.estMonAnnonce(vehicule)
          ? const PrototypePrimaryButton(
              label: 'C’est votre annonce',
              onPressed: null,
            )
          : PrototypePrimaryButton(
              label: 'Choisir un créneau',
              icon: Icons.arrow_forward_rounded,
              onPressed: () =>
                  context.push(MarketplacePaths.booking, extra: vehicule),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 210,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFFE2F6FB), Color(0xFFE3F8F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: PrototypeScooterArt(
                size: 168,
                bicycle: vehicule.type == TypeVehicule.velo,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            vehicule.nom,
            style: const TextStyle(
              color: PrototypeColors.ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                _iconeType(vehicule.type),
                size: 17,
                color: PrototypeColors.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${vehicule.type.libelle} · ${vehicule.quartier}',
                  style: const TextStyle(
                    color: PrototypeColors.muted,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          // Autonomie, vitesse et batterie ne sont connues que pour les
          // véhicules de démonstration : on ne les invente pas pour une
          // annonce publiée.
          if (!vehicule.id.startsWith('annonce-')) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              _SpecCard(
                icon: Icons.route_rounded,
                value: '${vehicule.autonomieKm} km',
                label: 'autonomie',
              ),
              const SizedBox(width: 8),
              _SpecCard(
                icon: Icons.speed_rounded,
                value: '${vehicule.vitesseMaxKmh} km/h',
                label: 'vitesse max.',
              ),
              const SizedBox(width: 8),
              _SpecCard(
                icon: Icons.battery_5_bar_rounded,
                value: '${vehicule.batterie} %',
                label: 'batterie',
              ),
            ],
          ),
          ],
          const SizedBox(height: 18),
          _WhiteCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: loueur.estMagasin
                      ? const Color(0xFFEDE7FB)
                      : PrototypeColors.soft,
                  child: loueur.estMagasin
                      ? const Icon(
                          Icons.storefront_outlined,
                          color: Color(0xFF6B4FD8),
                        )
                      : Text(
                          loueur.initiale,
                          style: const TextStyle(
                            color: PrototypeColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loueur.nom,
                        style: const TextStyle(
                          color: PrototypeColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          PrototypeBadge(label: loueur.type.libelle),
                          const PrototypeBadge(label: 'Téléphone'),
                          const PrototypeBadge(label: 'CIN'),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    PrototypeRating(
                      value: loueur.note.toStringAsFixed(1).replaceAll('.', ','),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${loueur.nombreLocations} locations',
                      style: const TextStyle(
                        color: PrototypeColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _PriceCard(
                label: 'Demi-journée',
                price: '${vehicule.prixDemiJournee} DT',
              ),
              const SizedBox(width: 8),
              _PriceCard(label: 'Journée', price: '${vehicule.prixJournee} DT'),
              const SizedBox(width: 8),
              _PriceCard(
                label: 'Caution',
                price: '${vehicule.caution} DT',
                muted: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _Notice(
            icon: Icons.lock_outline_rounded,
            text: 'Adresse exacte visible après acceptation de la demande.',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
