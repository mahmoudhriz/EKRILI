import 'package:ekrili/common/router/app_router.dart';
import 'package:ekrili/common/widgets/drawer/app_drawer.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/core/firebase/demarrage_firebase.dart';
import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/home/presentation/provider/location_provider.dart';
import 'package:ekrili/features/home/presentation/provider/scooter_provider.dart';
import 'package:ekrili/features/home/presentation/widgets/map_view.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:ekrili/features/marketplace/presentation/screens/mes_reservations_screen.dart';
import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

class MarketplaceHomeScreen extends ConsumerStatefulWidget {
  const MarketplaceHomeScreen({super.key});

  @override
  ConsumerState<MarketplaceHomeScreen> createState() =>
      _MarketplaceHomeScreenState();
}

class _MarketplaceHomeScreenState extends ConsumerState<MarketplaceHomeScreen> {
  String _selectedFilter = 'Tous';
  DateTime _selectedDate = DateTime.now();

  /// Pilote le panneau de la liste (bouton « Voir la carte »).
  final DraggableScrollableController _feuille =
      DraggableScrollableController();

  /// Hauteur occupée en haut par le menu, la recherche et les filtres.
  /// Le panneau ne doit jamais passer dessous, sinon sa poignée devient
  /// inaccessible (cas du téléphone en paysage).
  static const double _hauteurEntete = 215;

  @override
  void initState() {
    super.initState();
    // Une annonce publiée ou un créneau réservé met la liste à jour.
    MarketplaceStore.instance.addListener(_rafraichir);
  }

  @override
  void dispose() {
    MarketplaceStore.instance.removeListener(_rafraichir);
    _feuille.dispose();
    super.dispose();
  }

  void _rafraichir() {
    if (mounted) setState(() {});
  }

  /// Véhicules de l'API + annonces publiées ici, filtrés par catégorie et
  /// par date (le loueur doit avoir ouvert ce jour-là), triés par distance.
  List<Vehicule> _annonces(List<Scooter> scooters, Position? position) {
    final store = MarketplaceStore.instance;
    final liste = <Vehicule>[
      for (final scooter in scooters)
        if (scooter.status == 'available') store.vehiculePourScooter(scooter),
    ];
    for (final v in store.vehicules) {
      if (!liste.any((x) => x.id == v.id) && v.id.startsWith('annonce-')) {
        liste.add(v);
      }
    }
    final filtres = liste.where((v) {
      if (store.estRetiree(v)) return false;
      if (!v.disponibleLe(_selectedDate)) return false;
      return switch (_selectedFilter) {
        'Trottinettes' => v.type == TypeVehicule.trottinette,
        'Vélos électriques' => v.type == TypeVehicule.velo,
        'Magasins' => v.loueur.estMagasin,
        _ => true,
      };
    }).toList();
    if (position != null) {
      filtres.sort(
        (a, b) => _distance(position, a).compareTo(_distance(position, b)),
      );
    }
    return filtres;
  }

  @override
  Widget build(BuildContext context) {
    final scootersAsync = ref.watch(scootersNotifierProvider);
    final position = ref.watch(userLocationProvider).valueOrNull;

    return Scaffold(
      backgroundColor: PrototypeColors.background,
      drawer: const AppDrawer(),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          // Tailles du panneau calculées sur la hauteur réellement
          // disponible : en paysage, la liste s'arrête sous les filtres.
          final hauteur = contraintes.maxHeight;
          final paysage = hauteur < 520;
          final max = ((hauteur - _hauteurEntete) / hauteur).clamp(.3, .76);
          final min = paysage ? .1 : .2;
          final depart = max <= .36 ? max * .6 : .36;
          // Écran large et couché (BlueStacks, tablette, téléphone en
          // paysage) : la liste devient un panneau à droite, sur toute la
          // hauteur, et la carte reste visible à gauche.
          final cote =
              contraintes.maxWidth > contraintes.maxHeight &&
              contraintes.maxWidth >= 600;
          final largeurPanneau = (contraintes.maxWidth * .42).clamp(
            300.0,
            460.0,
          );
          Widget contenu(
            ScrollController? controleur, {
            required bool cote,
          }) => CustomScrollView(
            controller: controleur,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(17, 10, 17, 7),
                  child: Column(
                    children: [
                      if (!cote)
                        Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: PrototypeColors.line,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Véhicules près de vous',
                              style: TextStyle(
                                color: PrototypeColors.ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!cote)
                            TextButton.icon(
                              onPressed: () => _feuille.animateTo(
                                min,
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOut,
                              ),
                              icon: const Icon(Icons.map_outlined, size: 17),
                              label: const Text('Voir la carte'),
                              style: TextButton.styleFrom(
                                foregroundColor: PrototypeColors.muted,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          scootersAsync.valueOrNull == null
                              ? 'Des véhicules disponibles autour de vous'
                              : '${_annonces(scootersAsync.valueOrNull!, position).length} véhicule(s) disponible(s) le ${_dateLabel(_selectedDate)}',
                          style: const TextStyle(
                            color: PrototypeColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const _BandeauHorsLigne(),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
                sliver: scootersAsync.when(
                  data: (scooters) {
                    final filtered = _annonces(scooters, position);
                    if (filtered.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: _EmptyListings(
                          message: 'Aucun véhicule de cette catégorie libre ce jour-là.',
                        ),
                      );
                    }
                    return SliverList.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _ListingTile(
                          vehicule: filtered[index],
                          distance: position == null
                              ? null
                              : _distance(position, filtered[index]),
                          onTap: () => context.push(
                            MarketplacePaths.listing,
                            extra: filtered[index],
                          ),
                        ),
                      ),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: PrototypeColors.cyan,
                        ),
                      ),
                    ),
                  ),
                  error: (error, stack) => SliverToBoxAdapter(
                    child: _LoadError(
                      onRetry: () => ref.invalidate(scootersNotifierProvider),
                    ),
                  ),
                ),
              ),
            ],
          );
          // SizedBox.expand : sans lui, la pile prenait seulement la hauteur
          // de l'en-tête (≈ 160 px en portrait) ; la carte et la liste des
          // véhicules étaient écrasées sous les filtres.
          return SizedBox.expand(
            child: Stack(
              children: [
                // Même liste que le panneau : annonces publiées comprises, avec
                // les filtres de date et de catégorie (avant : seulement les
                // véhicules de démonstration).
                Positioned.fill(
                  child: MapView(
                    vehicules: scootersAsync.valueOrNull == null
                        ? const []
                        : _annonces(scootersAsync.valueOrNull!, position),
                  ),
                ),
                if (cote)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 0,
                    width: largeurPanneau,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: PrototypeColors.background,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x220D1626),
                            blurRadius: 18,
                            offset: Offset(-5, 0),
                          ),
                        ],
                      ),
                      child: SafeArea(child: contenu(null, cote: true)),
                    ),
                  )
                else
                  Positioned.fill(
                    child: DraggableScrollableSheet(
                      controller: _feuille,
                      initialChildSize: depart,
                      minChildSize: min,
                      maxChildSize: max,
                      snap: true,
                      snapSizes: [depart],
                      builder: (context, scrollController) => Container(
                        decoration: const BoxDecoration(
                          color: PrototypeColors.background,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x220D1626),
                              blurRadius: 18,
                              offset: Offset(0, -5),
                            ),
                          ],
                        ),
                        child: contenu(scrollController, cote: false),
                      ),
                    ),
                  ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: cote ? largeurPanneau : 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Builder(
                                builder: (context) => _MapIconButton(
                                  icon: Icons.menu_rounded,
                                  onTap: () =>
                                      Scaffold.of(context).openDrawer(),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _salutation(),
                                      style: const TextStyle(
                                        color: PrototypeColors.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_rounded,
                                          size: 15,
                                          color: PrototypeColors.cyan,
                                        ),
                                        SizedBox(width: 4),
                                        // Avant : « En Nekhilet, Ariana » écrit en
                                        // dur, avec une flèche qui n'ouvrait rien.
                                        Flexible(
                                          child: Text(
                                            'Autour de vous',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: PrototypeColors.ink,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              _MapIconButton(
                                icon: Icons.notifications_none_rounded,
                                onTap: () => afficherMessages(context),
                                showDot: MarketplaceStore.instance.nonLus > 0,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Material(
                            elevation: 3,
                            shadowColor: const Color(0x1A0D1626),
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: _chooseDate,
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                height: 52,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.search_rounded,
                                      color: PrototypeColors.ink,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        '${_dateLabel(_selectedDate)} · Journée',
                                        style: const TextStyle(
                                          color: PrototypeColors.ink,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const VerticalDivider(
                                      indent: 11,
                                      endIndent: 11,
                                      color: PrototypeColors.line,
                                    ),
                                    IconButton(
                                      onPressed: () => _showFilters(context),
                                      icon: const Icon(
                                        Icons.tune_rounded,
                                        color: PrototypeColors.ink,
                                        size: 20,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Filtres',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          SizedBox(
                            height: 38,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _CategoryChip(
                                  label: 'Tous',
                                  selected: _selectedFilter == 'Tous',
                                  onTap: () => _setFilter('Tous'),
                                ),
                                _CategoryChip(
                                  label: 'Trottinettes',
                                  icon: Icons.electric_scooter,
                                  selected: _selectedFilter == 'Trottinettes',
                                  onTap: () => _setFilter('Trottinettes'),
                                ),
                                _CategoryChip(
                                  label: 'Vélos électriques',
                                  icon: Icons.electric_bike,
                                  selected:
                                      _selectedFilter == 'Vélos électriques',
                                  onTap: () => _setFilter('Vélos électriques'),
                                ),
                                _CategoryChip(
                                  label: 'Magasins',
                                  icon: Icons.storefront_outlined,
                                  selected: _selectedFilter == 'Magasins',
                                  onTap: () => _setFilter('Magasins'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: cote ? largeurPanneau + 15 : 15,
                  bottom: cote ? 20 : hauteur * (depart + .03),
                  child: Column(
                    children: [
                      _MapIconButton(
                        icon: Icons.my_location_rounded,
                        onTap: () => ref.invalidate(userLocationProvider),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const _MarketplaceBottomBar(),
    );
  }

  void _setFilter(String filter) => setState(() => _selectedFilter = filter);

  /// « Bonjour » + le prénom de l'utilisateur connecté (avant : « Bonjour
  /// Salma » écrit en dur).
  String _salutation() {
    try {
      final prenom = getIt<StorageService>().getUser()?.firstName.trim() ?? '';
      return prenom.isEmpty ? 'Bonjour' : 'Bonjour $prenom';
    } catch (_) {
      return 'Bonjour';
    }
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      locale: const Locale('fr'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: PrototypeColors.ink,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: PrototypeColors.ink,
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: PrototypeColors.background,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filtrer les véhicules',
                style: TextStyle(
                  color: PrototypeColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Catégorie',
                style: TextStyle(
                  color: PrototypeColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Wrap(
                spacing: 8,
                children:
                    ['Tous', 'Trottinettes', 'Vélos électriques', 'Magasins']
                        .map(
                          (label) => ChoiceChip(
                            label: Text(label),
                            selected: _selectedFilter == label,
                            onSelected: (_) {
                              _setFilter(label);
                              Navigator.pop(context);
                            },
                            selectedColor: PrototypeColors.soft,
                          ),
                        )
                        .toList(),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  double _distance(Position position, Vehicule vehicule) =>
      Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        vehicule.latitude,
        vehicule.longitude,
      );

  String _dateLabel(DateTime date) {
    const weekdays = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];
    const months = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.',
    ];
    return '${weekdays[date.weekday - 1]} ${date.day} ${months[date.month - 1]}';
  }
}

class _ListingTile extends StatelessWidget {
  final Vehicule vehicule;
  final double? distance;
  final VoidCallback onTap;

  const _ListingTile({
    required this.vehicule,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final loueur = vehicule.loueur;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              PrototypeScooterArt(
                size: 66,
                bicycle: vehicule.type == TypeVehicule.velo,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicule.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PrototypeColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 8,
                          // Cyan pour les particuliers, violet pour les
                          // magasins (signifiance des codes, prototype).
                          backgroundColor: loueur.estMagasin
                              ? const Color(0xFFEDE7FB)
                              : PrototypeColors.softBlue,
                          child: loueur.estMagasin
                              ? const Icon(
                                  Icons.storefront_outlined,
                                  size: 10,
                                  color: Color(0xFF6B4FD8),
                                )
                              : Text(
                                  loueur.initiale,
                                  style: const TextStyle(
                                    color: PrototypeColors.ink,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${loueur.nom} ·',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: PrototypeColors.muted,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        PrototypeRating(
                          value: loueur.note
                              .toStringAsFixed(1)
                              .replaceAll('.', ','),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: PrototypeColors.muted,
                          size: 13,
                        ),
                        Flexible(
                          child: Text(
                            distance == null
                                ? vehicule.quartier
                                : _distanceLabel(distance!),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: PrototypeColors.muted,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        // Batterie connue seulement pour les véhicules de
                        // démonstration (pas inventée pour une annonce).
                        if (!vehicule.id.startsWith('annonce-')) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.battery_5_bar_rounded,
                            color: vehicule.batterie >= 30
                                ? const Color(0xFF0B8A63)
                                : PrototypeColors.gold,
                            size: 14,
                          ),
                          Text(
                            '${vehicule.batterie} %',
                            style: const TextStyle(
                              color: PrototypeColors.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'dès',
                    style: TextStyle(color: PrototypeColors.muted, fontSize: 9),
                  ),
                  Text(
                    '${vehicule.prixDemiJournee} DT',
                    style: const TextStyle(
                      color: PrototypeColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'demi-journée',
                    style: TextStyle(color: PrototypeColors.muted, fontSize: 8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _distanceLabel(double meters) {
    if (meters >= 1000) return '${(meters / 1000).toStringAsFixed(1)} km';
    return '${meters.round()} m';
  }
}

class _EmptyListings extends StatelessWidget {
  final String message;

  const _EmptyListings({
    this.message = 'Aucun véhicule disponible à proximité.',
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 30),
    child: Column(
      children: [
        const Icon(
          Icons.electric_scooter_outlined,
          size: 38,
          color: PrototypeColors.muted,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: PrototypeColors.muted),
        ),
      ],
    ),
  );
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        const Text(
          'Impossible de charger les véhicules.',
          style: TextStyle(color: PrototypeColors.ink),
        ),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 7),
    child: ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: selected ? PrototypeColors.ink : PrototypeColors.muted,
            ),
            const SizedBox(width: 5),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: PrototypeColors.green,
      side: BorderSide(
        color: selected ? PrototypeColors.green : PrototypeColors.line,
      ),
      labelStyle: TextStyle(
        color: selected ? PrototypeColors.ink : PrototypeColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    ),
  );
}

class _MapIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  const _MapIconButton({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) => Material(
    elevation: 3,
    shadowColor: const Color(0x220D1626),
    color: Colors.white,
    shape: const CircleBorder(),
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 42,
        height: 42,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: PrototypeColors.ink, size: 21),
            if (showDot)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: PrototypeColors.coral,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _MarketplaceBottomBar extends StatelessWidget {
  const _MarketplaceBottomBar();

  @override
  Widget build(BuildContext context) => BottomAppBar(
    color: Colors.white,
    elevation: 10,
    height: 68,
    padding: const EdgeInsets.symmetric(horizontal: 9),
    // Chaque bouton prend une part égale : sur un écran étroit (360 px),
    // « Réservations » ne déborde plus.
    child: Row(
      children: [
        _NavButton(
          icon: Icons.explore_outlined,
          label: 'Explorer',
          selected: true,
          onTap: () => context.go('/home'),
        ),
        _NavButton(
          icon: Icons.calendar_month_outlined,
          label: 'Réservations',
          onTap: () => context.push(MarketplacePaths.reservations),
        ),
        _AddListingButton(onTap: () => context.push(MarketplacePaths.publish)),
        _NavButton(
          icon: Icons.notifications_none_rounded,
          label: 'Alertes',
          onTap: () => afficherMessages(context),
        ),
        _NavButton(
          icon: Icons.person_outline_rounded,
          label: 'Profil',
          onTap: () => context.push(AppPaths.profile),
        ),
      ],
    ),
  );
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 21,
              color: selected ? PrototypeColors.ink : PrototypeColors.muted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? PrototypeColors.ink : PrototypeColors.muted,
                fontSize: 9,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AddListingButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddListingButton({required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      width: 48,
      height: 43,
      decoration: BoxDecoration(
        color: PrototypeColors.ink,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
    ),
  );
}

/// Bandeau visible quand Firebase est prévu mais ne répond pas : les
/// demandes ne partiraient pas chez le loueur.
class _BandeauHorsLigne extends StatelessWidget {
  const _BandeauHorsLigne();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<EtatFirebase>(
    valueListenable: etatFirebase,
    builder: (context, etat, _) {
      if (etat != EtatFirebase.horsLigne && etat != EtatFirebase.connexion) {
        return const SizedBox.shrink();
      }
      final enCours = etat == EtatFirebase.connexion;
      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF0B43C)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 18,
              color: Color(0xFF8A5A00),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                enCours ? 'Connexion au serveur…' : 'Hors ligne : vos demandes ne sont pas envoyées aux loueurs.',
                style: const TextStyle(
                  color: Color(0xFF5C3B00),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (!enCours)
              TextButton(
                onPressed: demarrerFirebase,
                child: const Text('Réessayer'),
              ),
          ],
        ),
      );
    },
  );
}
