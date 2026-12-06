# EKRILI

Application mobile Flutter pour louer un vélo électrique ou une trottinette à un particulier ou à un magasin, à la demi-journée ou à la journée. Le paiement se fait en espèces à la remise, et un contrat est signé dans l'application.

Projet mobile SUP'COM 2026/2027 · Encadrante : Dr. Maroua Nouioua
Équipe : Taieb Dabbech, Raed Ben Betaieb, Rania Mediouni, Nour Elhadj, Mahmoud Hriz

## Lancer l'application

1. Installer Flutter, puis vérifier avec `flutter doctor`.
2. Dans le dossier du projet : `flutter pub get`
3. `flutter run`, puis choisir Chrome, Windows ou un émulateur Android.

Le fichier `assets/config/app.env` contient `DEMO_MODE=true` : **l'application tourne sans serveur**.
- Inscription ou connexion avec n'importe quel numéro tunisien à 8 chiffres.
- Le code SMS de démonstration est **123456**.
- Quatre véhicules de démonstration apparaissent autour de Tunis.

Pour utiliser le vrai serveur, mettre `DEMO_MODE=false` et renseigner les adresses de l'API dans `assets/config/app.env`.

Tests : `flutter test`

## Télécharger l'application (APK)

À chaque push sur `main`, GitHub construit l'application tout seul (`.github/workflows/build.yml`) :

1. Sur GitHub, onglet **Actions**, puis le dernier passage « Construire EKRILI » (coche verte).
2. En bas, section **Artifacts** : télécharger **EKRILI-android-apk**.
3. Dézipper, envoyer `app-release.apk` sur un téléphone Android et l'ouvrir pour l'installer
   (autoriser « sources inconnues » si le téléphone le demande).

Le bouton **Run workflow** dans l'onglet Actions relance la construction à tout moment.

## Organisation du code

Chaque fonctionnalité est rangée en trois couches :

| Couche | Rôle | Exemple |
|---|---|---|
| `data` | parle au serveur (ou au mode démo) | `auth_service.dart` |
| `domain` | les objets et les règles, sans Flutter | `create_user_request.dart` |
| `presentation` | les écrans et leur état (Riverpod) | `auth_screen.dart` |

Outils : Riverpod pour l'état, GoRouter pour la navigation, GetIt + injectable pour créer les services, Hive pour garder l'utilisateur connecté, flutter_map pour la carte OpenStreetMap.

## Les écrans d'EKRILI

| Écran | Fichier |
|---|---|
| Accueil, inscription, code SMS | `features/onboarding`, `features/auth` |
| Carte et liste des véhicules | `features/marketplace/.../marketplace_home_screen.dart` |
| Fiche, créneau, demande envoyée | `marketplace_flow_screens.dart` |
| Espace propriétaire, remise, contrat | `marketplace_flow_screens.dart` |
| Location en cours, retour, publier une annonce | `marketplace_flow_screens.dart` |

Les prix d'exemple sont dans `features/marketplace/domain/tarifs_demo.dart`.

## Ce qui reste à faire

- Remplacer le modèle `Scooter` (trottinette en libre-service) par la classe `Vehicule` du diagramme de classes : loueur, type, prix, caution, disponibilités.
- Créer de vraies réservations quand on appuie sur « Envoyer la demande ».
- Choisir le serveur : Firebase, comme dans les diagrammes, ou l'API actuelle.
- Retirer, après accord de l'équipe, les fonctions hors projet : scan QR, portefeuille, codes promo.

Le détail des corrections est dans `CHANGEMENTS.md`.
