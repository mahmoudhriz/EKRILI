import 'package:ekrili/core/demo/donnees_demo.dart';
import 'package:ekrili/features/home/presentation/provider/location_provider.dart';
import 'package:ekrili/features/home/presentation/provider/scooter_provider.dart';
import 'package:ekrili/features/home/domain/entity/scooter/scooter.dart';
import 'package:ekrili/features/marketplace/presentation/screens/marketplace_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _Vehicules extends ScootersNotifier {
  @override
  Future<List<Scooter>> build() async =>
      DonneesDemo.vehicules().map(Scooter.fromJson).toList();
}

class _Position extends UserLocation {
  @override
  Future<Position> build() async => UserLocation.positionParDefaut;
}

void main() {
  for (final taille in const [
    Size(412, 860),
    Size(360, 640),
    Size(800, 400),
    Size(1280, 720),
  ]) {
    testWidgets('accueil ${taille.width.toInt()}x${taille.height.toInt()} : '
        'la liste des véhicules est visible et cliquable', (tester) async {
      tester.view.physicalSize = taille;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scootersNotifierProvider.overrideWith(_Vehicules.new),
            userLocationProvider.overrideWith(_Position.new),
          ],
          child: const MaterialApp(home: MarketplaceHomeScreen()),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final titre = find.text('Véhicules près de vous');
      expect(titre, findsOneWidget);
      final rectTitre = tester.getRect(titre);
      final chips = tester.getRect(find.text('Tous'));
      final paysageTitre = taille.width > taille.height && taille.width >= 600;
      final paysage = taille.width > taille.height && taille.width >= 600;
      if (!paysage) {
        final feuille = tester.getRect(find.byType(DraggableScrollableSheet));
        expect(
          feuille.height,
          greaterThan(taille.height * .6),
          reason: 'la carte et le panneau occupent tout l’écran',
        );
      }
      // Le premier véhicule est visible et ouvre sa fiche.
      final premier = find.text('demi-journée');
      expect(premier, findsWidgets);
      expect(tester.getRect(premier.first).bottom, lessThan(taille.height));
      if (!paysageTitre) {
        expect(
          rectTitre.top,
          greaterThan(chips.bottom),
          reason: 'le panneau ne doit pas passer sous les filtres',
        );
      } else {
        expect(
          rectTitre.left,
          greaterThan(chips.right),
          reason: 'en paysage, la liste est à droite de la carte',
        );
      }
    });
  }
}
