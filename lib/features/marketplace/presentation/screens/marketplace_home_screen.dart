import 'package:ekrili/common/router/app_router.dart';
import 'package:ekrili/common/widgets/drawer/app_drawer.dart';
import 'package:ekrili/core/configs/services/storage/storage_service.dart';
import 'package:ekrili/core/di/service_locator/service_locator.dart';
import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:ekrili/features/marketplace/domain/tarifs_demo.dart';
import 'package:ekrili/features/home/presentation/provider/location_provider.dart';
import 'package:ekrili/features/home/presentation/provider/scooter_provider.dart';
import 'package:ekrili/features/home/presentation/widgets/map_view.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:ekrili/features/marketplace/presentation/widgets/prototype_widgets.dart';
import 'package:ekrili/features/notifications/presentation/modals/notification_modal.dart';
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

  @override
  Widget build(BuildContext context) {
    final scootersAsync = ref.watch(scootersNotifierProvider);
    final position = ref.watch(userLocationProvider).valueOrNull;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: PrototypeColors.background,
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          const Positioned.fill(child: MapView()),
          Positioned.fill(
            child: DraggableScrollableSheet(
              initialChildSize: .36,
              minChildSize: .23,
              maxChildSize: .76,
              snap: true,
              snapSizes: const [.36, .76],
              builder: (context, scrollController) => Container(
                decoration: const BoxDecoration(
                  color: PrototypeColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x220D1626),
                      blurRadius: 18,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(17, 10, 17, 7),
                        child: Column(
                          children: [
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
                                TextButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(
                                    Icons.swap_vert_rounded,
                                    size: 17,
                                  ),
                                  label: const Text('Plus proches'),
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
                                    : '${scootersAsync.valueOrNull!.where((s) => s.status == 'available').length} véhicules disponibles',
                                style: const TextStyle(
                                  color: PrototypeColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
                      sliver: scootersAsync.when(
                        data: (scooters) {
                          final available =
                              scooters
                                  .where(
                                    (scooter) => scooter.status == 'available',
                                  )
                                  .toList()
                                ..sort((first, second) {
                                  if (position == null) return 0;
                                  return _distance(
                                    position,
                                    first,
                                  ).compareTo(_distance(position, second));
                                });
                          final filtered =
                              _selectedFilter == 'Tous' ||
                                  _selectedFilter == 'Trottinettes'
                              ? available
                              : <Scooter>[];
                          if (filtered.isEmpty) {
                            return const SliverToBoxAdapter(
                              child: _EmptyListings(
                                message: 'Aucun véhicule de cette catégorie à proximité.',
                              ),
                            );
                          }
                          return SliverList.builder(
                            itemCount: filtered.length,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: _ListingTile(
                                scooter: filtered[index],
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
                            onRetry: () =>
                                ref.invalidate(scootersNotifierProvider),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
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
                          onTap: () => Scaffold.of(context).openDrawer(),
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
                                Flexible(
                                  child: Text(
                                    'En Nekhilet, Ariana',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: PrototypeColors.ink,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: PrototypeColors.ink,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _MapIconButton(
                        icon: Icons.notifications_none_rounded,
                        onTap: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const NotificationModal(),
                        ),
                        showDot: true,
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
                        padding: const EdgeInsets.symmetric(horizontal: 13),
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
                          selected: _selectedFilter == 'Vélos électriques',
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
          Positioned(
            right: 15,
            bottom: screenHeight * .39,
            child: Column(
              children: [
                _MapIconButton(
                  icon: Icons.my_location_rounded,
                  onTap: () => ref.invalidate(userLocationProvider),
                ),
                const SizedBox(height: 9),
                _MapIconButton(
                  icon: Icons.qr_code_scanner_rounded,
                  onTap: () => context.push('/scanner'),
                  filled: true,
                ),
              ],
            ),
          ),
        ],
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
                'Disponibilité',
                style: TextStyle(
                  color: PrototypeColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Wrap(
                spacing: 8,
                children: ['Tous', 'Trottinettes', 'Vélos électriques']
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

  double _distance(Position position, Scooter scooter) =>
      Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        scooter.latitude,
        scooter.longitude,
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
  final Scooter scooter;
  final double? distance;
  final VoidCallback onTap;

  const _ListingTile({
    required this.scooter,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
              const PrototypeScooterArt(size: 66),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scooter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PrototypeColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Row(
                      children: [
                        CircleAvatar(
                          radius: 8,
                          backgroundColor: PrototypeColors.soft,
                          child: Text(
                            'K',
                            style: TextStyle(
                              color: PrototypeColors.ink,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Karim M. ·',
                          style: TextStyle(
                            color: PrototypeColors.muted,
                            fontSize: 10,
                          ),
                        ),
                        PrototypeRating(),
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
                        Text(
                          distance == null
                              ? scooter.lastStation
                              : _distanceLabel(distance!),
                          style: const TextStyle(
                            color: PrototypeColors.muted,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.battery_5_bar_rounded,
                          color: scooter.batteryLevel >= 30
                              ? const Color(0xFF0B8A63)
                              : PrototypeColors.gold,
                          size: 14,
                        ),
                        Text(
                          '${scooter.batteryLevel} %',
                          style: const TextStyle(
                            color: PrototypeColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'dès',
                    style: TextStyle(color: PrototypeColors.muted, fontSize: 9),
                  ),
                  Text(
                    '${TarifsDemo.demiJournee} DT',
                    style: TextStyle(
                      color: PrototypeColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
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
  final bool filled;

  const _MapIconButton({
    required this.icon,
    required this.onTap,
    this.showDot = false,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) => Material(
    elevation: 3,
    shadowColor: const Color(0x220D1626),
    color: filled ? PrototypeColors.ink : Colors.white,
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
            Icon(
              icon,
              color: filled ? Colors.white : PrototypeColors.ink,
              size: 21,
            ),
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
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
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
          onTap: () => context.push(AppPaths.rideHistory),
        ),
        _AddListingButton(onTap: () => context.push(MarketplacePaths.publish)),
        _NavButton(
          icon: Icons.notifications_none_rounded,
          label: 'Alertes',
          onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const NotificationModal(),
          ),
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
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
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
            style: TextStyle(
              color: selected ? PrototypeColors.ink : PrototypeColors.muted,
              fontSize: 9,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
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
