# Corrections du 3 décembre 2026

## Avant tout : le dépôt GitHub ne compile plus

Le dernier commit sur GitHub (« Update main.dart ») ajoute la ligne `import all` dans `lib/main.dart`. Ce n'est pas du Dart valide, donc plus personne ne peut lancer l'application.

Ce dossier part de la version d'avant ce commit. En envoyant ce dossier sur GitHub, le problème disparaît.

## 1. L'application tourne sans serveur (mode démo)

Avant, toutes les requêtes partaient vers `http://10.0.2.2`, un serveur qui n'est pas dans le dépôt. Sans lui, on restait bloqué à l'écran de connexion.

Maintenant, avec `DEMO_MODE=true` dans `assets/config/app.env` :
- l'inscription et la connexion marchent avec n'importe quel numéro tunisien, et le code SMS est **123456** ;
- quatre véhicules de démonstration apparaissent autour de Tunis.

Avec `DEMO_MODE=false`, l'application appelle de nouveau le serveur, sans autre changement.

Fichiers : `lib/core/demo/donnees_demo.dart` (nouveau), `environment_config.dart`, `auth_service.dart`, `scooter_service.dart`, `assets/config/app.env`.

## 2. Plus fidèle à nos diagrammes et à nos décisions

- **CIN à l'inscription.** Nouveau champ « Numéro de CIN » (8 chiffres), envoyé au serveur avec le compte. Il était dans le diagramme de cas d'utilisation et dans le diagramme de classes, mais pas dans l'application.
- **Confirmation avant l'envoi.** « Envoyer la demande » affiche d'abord un récapitulatif (date, créneau, location, caution, total en espèces), comme dans le diagramme de séquence 2.
- **Vraies dates.** Le choix du jour affiche les cinq prochains jours, au lieu de « Lun 23 » à « Ven 27 » écrits en dur. Le titre du créneau suit le jour choisi.
- **Prix au même endroit.** Les prix étaient écrits à une dizaine d'endroits. Ils sont maintenant dans `lib/features/marketplace/domain/tarifs_demo.dart`.
- **Tunisie.** La requête d'inscription envoyait `'location': 'Saudi Arabia'`. Elle envoie maintenant `'Tunisie'`.

## 3. Petits bugs corrigés

- **Chrome.** Le stockage local (Hive) cherchait un dossier « Documents » qui n'existe pas sur le web. L'application plantait au démarrage avec `flutter run -d chrome`. Elle utilise maintenant `Hive.initFlutter()`.
- **« Bonjour Salma ».** Le prénom était écrit en dur sur l'accueil. C'est maintenant le prénom de la personne connectée.
- **Français par défaut.** L'application démarrait en anglais alors que tous les écrans sont en français. Le français est ajouté (tous les textes traduits) et devient la langue par défaut. Dans Paramètres, la langue tourne entre français, anglais et arabe.
- **Raccourci d'inscription (`registerUserBackdoor`).** Le délai n'était pas attendu (`await` manquant) et le bouton restait en chargement.
- **Mémoire.** Six champs de l'écran d'inscription n'étaient jamais libérés.
- **Carte.** Les messages « Loading map... », « Error loading map » et « Retry » sont traduits.

## 4. Dépôt

- `README.md` réécrit en français : comment lancer l'application et comment le code est organisé.
- `.gitignore` : le dossier `android/build/` (fichiers produits par la compilation) n'ira plus sur GitHub. Il a été retiré de ce dossier.
- Nouveau fichier de tests `test/mode_demo_test.dart` : 5 tests qui vérifient que le mode démo marche sans réseau.

## À vérifier sur vos ordinateurs

Je n'ai pas pu installer Flutter dans mon environnement, donc ce code n'a pas été compilé ici. Lancez dans l'ordre :

```
flutter pub get
flutter analyze
flutter test
flutter run
```

Si une erreur apparaît, envoyez le message tel quel.

## Ce que je n'ai pas changé (à décider en équipe)

- Le modèle `Scooter` (trottinette en libre-service, avec batterie et station) au lieu de la classe `Vehicule` du diagramme. À cause de lui, les filtres « Vélos électriques » et « Magasins » de l'accueil restent vides.
- Les fonctions qui ne sont pas dans nos diagrammes : scan QR, portefeuille, codes promo, course en direct.
- Firebase, comme dans nos diagrammes, ou le serveur actuel.
- La caution : 150 DT dans l'application, 100 DT dans le prototype de l'Objectif 3.
- Les couleurs : l'application est claire, le prototype de l'Objectif 3 était bleu nuit.
