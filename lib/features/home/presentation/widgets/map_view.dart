import 'package:ekrili/features/home/presentation/provider/location_provider.dart';
import 'package:ekrili/features/home/presentation/provider/scooter_provider.dart';
import 'package:ekrili/features/home/presentation/widgets/location_permission_handler.dart';
import 'package:ekrili/features/marketplace/data/marketplace_store.dart';
import 'package:ekrili/features/marketplace/domain/modeles.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_flow_screens.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';

class MapView extends ConsumerStatefulWidget {
  const MapView({super.key});

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  final MapController mapController = MapController();
  List<Marker> scooterMarkers = [];

  @override
  Widget build(BuildContext context) {
    return LocationPermissionHandler(
      child: _buildMap(),
    );
  }

  Widget _buildMap() {
    final locationAsync = ref.watch(userLocationProvider);
    final scootersAsync = ref.watch(scootersNotifierProvider);

    return locationAsync.when(
      data: (location) {
        final userLatLng = LatLng(location.latitude, location.longitude);
        final userMarker = Marker(
          point: userLatLng,
          width: 40,
          height: 40,
          child: Icon(
            Icons.location_on,
            color: Colors.teal[700],
            size: 40,
          ),
        );
        scootersAsync.whenData((scooters) {
          scooterMarkers = scooters
              .where((scooter) => scooter.status == 'available')
              .map((scooter) {
            final vehicule =
                MarketplaceStore.instance.vehiculePourScooter(scooter);
            // Prix sur chaque repère (guidage) ; violet pour les magasins,
            // cyan pour les particuliers (signifiance des codes).
            final couleur = vehicule.loueur.estMagasin
                ? const Color(0xFF6B4FD8)
                : const Color(0xFF0D1626);
            return Marker(
              point: LatLng(vehicule.latitude, vehicule.longitude),
              width: 76,
              height: 34,
              child: GestureDetector(
                // Le client ouvre la fiche du véhicule depuis la carte.
                onTap: () =>
                    context.push(MarketplacePaths.listing, extra: vehicule),
                child: Container(
                  decoration: BoxDecoration(
                    color: couleur,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        offset: Offset(0, 2),
                        blurRadius: 4,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        vehicule.type == TypeVehicule.velo
                            ? Icons.electric_bike
                            : Icons.electric_scooter,
                        color: Colors.white,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${vehicule.prixDemiJournee} DT',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList();
        });

        return FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: userLatLng,
            initialZoom: 15.0,
            maxZoom: 18,
            minZoom: 3,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'tn.supcom.ekrili',
            ),
            MarkerLayer(
              markers: [userMarker], // les véhicules sont dans la couche groupée
            ),
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                maxClusterRadius: 45,
                size: const Size(40, 40),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(50),
                maxZoom: 15,
                markers: scooterMarkers,
                builder: (context, markers) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.orange[700],
                    ),
                    child: Center(
                      child: Text(
                        markers.length.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
            ),
            SizedBox(height: 16),
            Text('Chargement de la carte…'),
          ],
        ),
      ),
      error: (error, stack) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 48),
            SizedBox(height: 16),
            const Text(
              'Impossible d\'afficher la carte. Vérifiez que la localisation est activée.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => ref.refresh(userLocationProvider),
              child: Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }


}
