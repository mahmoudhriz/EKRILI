import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'location_provider.g.dart';

/// Position de l'utilisateur.
///
/// Si la localisation est refusée, coupée ou trop lente, on centre la carte
/// sur Tunis au lieu de bloquer l'écran : l'application reste utilisable
/// (et la démo marche même sur un PC sans GPS).
@riverpod
class UserLocation extends _$UserLocation {
  Position? _lastKnownPosition;

  /// Centre de Tunis (Les Berges du Lac), proche des véhicules de démo.
  static final Position positionParDefaut = Position(
    latitude: 36.8380,
    longitude: 10.2350,
    timestamp: DateTime.fromMillisecondsSinceEpoch(0),
    accuracy: 0,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  FutureOr<Position> build() async {
    return _getCurrentPosition();
  }

  Future<Position> _getCurrentPosition() async {
    if (_lastKnownPosition != null) return _lastKnownPosition!;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return positionParDefaut;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return positionParDefaut;
      }
      final position = await Geolocator.getCurrentPosition()
          .timeout(const Duration(seconds: 10));
      _lastKnownPosition = position;
      return position;
    } catch (_) {
      return positionParDefaut;
    }
  }

  Future<void> refresh() async {
    _lastKnownPosition = null;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getCurrentPosition());
  }
}
