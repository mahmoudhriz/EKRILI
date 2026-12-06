import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

/// Demande la localisation une seule fois, puis affiche toujours la carte.
///
/// Avant : la demande repartait à chaque rafraîchissement de l'écran, et un
/// refus bloquait toute l'application sur un message en anglais. Maintenant,
/// en cas de refus, la carte s'affiche centrée sur Tunis avec un message.
class LocationPermissionHandler extends StatefulWidget {
  final Widget child;

  const LocationPermissionHandler({super.key, required this.child});

  @override
  State<LocationPermissionHandler> createState() =>
      _LocationPermissionHandlerState();
}

class _LocationPermissionHandlerState extends State<LocationPermissionHandler> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _verifier());
  }

  Future<void> _verifier() async {
    String? message;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        message = 'Localisation désactivée : la carte est centrée sur Tunis.';
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          message = 'Localisation refusée : la carte est centrée sur Tunis.';
        }
      }
    } catch (_) {
      message = 'Localisation indisponible : la carte est centrée sur Tunis.';
    }
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
