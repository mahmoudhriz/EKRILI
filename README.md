# EKRILI

Application mobile pour louer un vélo électrique ou une trottinette électrique à un particulier ou à un magasin, en Tunisie.
On réserve à l'avance un créneau (matin, après-midi ou journée), à un **prix fixe** connu avant de réserver.
On paie **en espèces** à la remise, et un **contrat** est signé dans l'application.

Projet mobile SUP'COM 2026/2027 · Encadrante : Dr. Maroua Nouioua
Équipe : Taieb Dabbech (coordinateur), Raed Ben Betaieb, Rania Mediouni, Nour Elhadj, Mahmoud Hriz

| | |
|---|---|
| Application | Flutter (Android, web) |
| Backend | Firebase : Authentication + Cloud Firestore |
| Carte | OpenStreetMap (flutter_map) |
| Intégration continue | GitHub Actions : analyse, tests, APK, version web |
| Architecture détaillée | [ARCHITECTURE.md](ARCHITECTURE.md) |

---

## 1. Fonctionnalités

### Côté client
- **Explorer** les véhicules sur la carte et dans la liste (annonces publiées comprises). Le prix est affiché sur chaque repère, en violet pour les magasins. En paysage (tablette, BlueStacks), la liste s'affiche à droite de la carte.
- **Filtrer** par type (trottinettes, vélos électriques, magasins) et par date : seuls les véhicules ouverts ce jour-là apparaissent.
- **Réserver un créneau** sur 7 jours. Un créneau déjà pris est grisé (« Déjà réservé »), un créneau déjà commencé n'est plus proposé, un jour fermé par le loueur est marqué « Fermé ».
- **Suivre sa demande** : en attente, acceptée (l'adresse exacte et le projet de contrat s'affichent), refusée (avec le motif), annulée.
- **Mes réservations** et **Messages** : chaque changement de statut envoie un message.
- **Annuler** une demande, avec confirmation.
- **Appeler le loueur** (ouvre le téléphone) et **signaler un problème** pendant la location (panne, crevaison, accident…), enregistré dans Firestore.
- **Rendre le véhicule, noter le loueur et clôturer** la location, après une confirmation (véhicule rendu, caution récupérée).
- Un **bandeau « Hors ligne »** s'affiche si Firebase ne répond pas, et une demande n'est jamais gardée sur le seul téléphone : elle part au loueur ou un message d'erreur s'affiche.

### Côté loueur (particulier ou magasin)
- **Publier une annonce** : type, particulier ou magasin, prix demi-journée et journée, caution, quartier, adresse exacte, jours ouverts. L'annonce est placée à la position GPS du loueur.
- **Retirer une annonce** de la carte.
- **Espace loueur** : accepter une demande, ou la refuser avec un motif obligatoire.
- **Remise du véhicule** : vérification des 4 faces, check-list de sécurité, contrôle de la CIN, espèces reçues.
- **Remise et contrat** : le contrat n'est signé qu'à la remise (code SMS, signature au doigt) ; avant, le client lit le projet de contrat. Le contrat signé reste consultable par les deux.
- **Clôturer la location** après une confirmation : véhicule rendu dans le même état, caution rendue. Le client est prévenu.
- Chaque action (accepter, refuser, remise, contrat, retour) attend l'enregistrement en ligne : en cas d'échec, l'écran revient en arrière et affiche l'erreur.

### Comptes
- **Inscription** avec nom, téléphone, e-mail, CIN, date de naissance.
- **Une CIN ne peut servir qu'une fois**, vérifié par Firebase sur tous les téléphones (diagramme de séquence 1 corrigé).
- **Connexion** par numéro de téléphone et code SMS. **Renvoyer le code** fonctionne.
- **Déconnexion** : les annonces et réservations du compte disparaissent du téléphone ; le compte suivant ne les voit pas.

### Prévu, pas encore fait
- Vrais SMS avec Firebase Authentication (aujourd'hui : code de démonstration `123456`).
- Envoi du contrat par e-mail et notifications push (Cloud Functions, forfait Blaze de Firebase).
- Photos de l'état des lieux stockées dans l'application (aujourd'hui : les faces sont cochées et l'heure inscrite au contrat).
- Itinéraire jusqu'au véhicule, favoris, avis affichés sur la fiche.

### Limites connues
- **Un compte suit le téléphone où il a été créé.** L'identité Firebase est anonyme (une par téléphone). Se connecter avec ce compte sur un autre téléphone affiche son profil, mais pas ses annonces ni ses réservations ; un message le signale. La vraie authentification par SMS de Firebase réglera ce point (ajouter l'empreinte SHA-1 de la clé du projet dans la console).
- Le thème sombre et les langues anglais / arabe ont été retirés : les écrans de location n'étaient qu'en partie traduits.

---

## 2. Installer et lancer l'application (frontend)

### Prérequis
- [Flutter](https://docs.flutter.dev/get-started/install) (canal *stable*, Dart 3.13 ou plus récent). Vérifier avec `flutter doctor`.
- Pour Android : Android Studio et un émulateur, ou un téléphone en mode développeur.
- Git.

### Étapes
```bash
git clone https://github.com/mahmoudhriz/EKRILI.git
cd EKRILI
flutter pub get
flutter run            # choisir un émulateur Android, un téléphone ou Chrome
```

### Se connecter pendant une démo
| | |
|---|---|
| Numéro de test Firebase | `+216 98 123 456` |
| Code SMS | `123456` |

La première fois, **inscrivez-vous** avec ce numéro : la connexion n'accepte que les numéros qui ont un compte.
Pour montrer le refus d'une CIN déjà utilisée, inscrivez un deuxième compte avec la même CIN.

### Réglages (`assets/config/app.env`)
| Clé | Valeur | Effet |
|---|---|---|
| `DEMO_MODE` | `true` | Code SMS de démonstration, 4 véhicules de démo autour de Tunis |
| `FIREBASE` | `true` | Comptes, annonces et réservations enregistrés dans Firestore et partagés entre téléphones |

Sans Internet, ou sur la version web, l'application continue en mémoire : elle ne bloque jamais au démarrage.

### Lancer les tests
```bash
flutter test           # 39 tests : règles de réservation, enregistrement en ligne, synchronisation, mode démo, mise en page de l'accueil (portrait et paysage)
flutter analyze
```

### Construire l'APK
```bash
flutter build apk --release
```
Le fichier est dans `build/app/outputs/flutter-apk/app-release.apk`.

Sans installer Flutter : sur GitHub, onglet **Actions**, dernier « Construire EKRILI » réussi, section **Artifacts**, puis **EKRILI-android-apk**.
L'APK est signé avec la clé fixe du projet (`android/app/ekrili-projet.jks`) : chaque nouvelle version s'installe par-dessus la précédente.

---

## 3. Installer et lancer le backend (Firebase)

EKRILI n'a pas de serveur à lancer : le backend est le projet Firebase **`ekrili-supcom`**, déjà créé et configuré.
L'application s'y connecte toute seule grâce à `lib/firebase_options.dart` et `android/app/google-services.json`.

### Ce qui est en place
| Service | Réglage |
|---|---|
| Cloud Firestore | Base `(default)`, région `europe-west1` |
| Authentication | Connexion anonyme (identité du téléphone) et Téléphone (numéro de test ci-dessus) |
| Règles de sécurité | `firebase/firestore.rules` — **à republier** après la mise à jour du 21/12 (nouvelle collection `signalements`) |
| Forfait | Spark (gratuit) |

### Refaire le backend dans un autre projet Firebase
1. Sur https://console.firebase.google.com : **Créer un projet**.
2. **Firestore Database → Créer une base de données**, en mode production, région `europe-west1`.
3. **Authentication → Commencer**, puis activer **Anonyme** et **Téléphone**. Ajouter le numéro de test `+216 98 123 456` / `123456`.
4. **Paramètres du projet → Ajouter une application Android**, package `tn.supcom.ekrili`, puis remplacer `android/app/google-services.json` et les valeurs de `lib/firebase_options.dart`.
5. Publier les règles, au choix :
   - dans la console : **Firestore → Règles**, coller le contenu de `firebase/firestore.rules`, puis **Publier** ;
   - en ligne de commande :
     ```bash
     npm install -g firebase-tools
     firebase login
     firebase deploy --only firestore:rules,firestore:indexes
     ```

Données de démo facultatives : voir `scripts/firestore/` et [DEPLOIEMENT.md](DEPLOIEMENT.md).

---

## 4. Architecture en bref

```mermaid
flowchart LR
  subgraph App["Application Flutter"]
    P["Présentation<br/>écrans, carte"] --> L["Logique métier<br/>MarketplaceStore, AuthController"] --> D["Données<br/>PersistanceFirestore, ComptesFirestore"]
  end
  D --> FS[("Cloud Firestore")]
  D --> FA["Firebase Auth"]
  P --> OSM["OpenStreetMap"]
```

Le détail (couches, collections, trajet d'une réservation, sécurité) est dans **[ARCHITECTURE.md](ARCHITECTURE.md)**.

### Organisation des dossiers
```
lib/
├── main.dart                    démarrage : configuration, Firebase, session
├── firebase_options.dart        adresse du projet Firebase
├── core/
│   ├── firebase/                démarrage Firebase, comptes utilisateurs
│   ├── demo/                    données du mode démo
│   └── configs/, di/            thème, stockage, injection de dépendances
├── common/router/               navigation (GoRouter)
└── features/
    ├── auth/                    inscription, connexion, code SMS
    ├── onboarding/              écran d'accueil
    ├── profile/                 profil et paramètres
    ├── home/                    carte et position
    └── marketplace/
        ├── domain/              modèles du diagramme de classes
        ├── data/                logique métier + Firestore
        └── presentation/screens/flow/   un fichier par écran du parcours
test/                            tests automatiques
firebase/                        règles de sécurité, index, données de démo
.github/workflows/build.yml      intégration continue
```

---

## 5. Documents du projet
| Fichier | Contenu |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Architecture, backend, API, communication app ↔ Firebase |
| [AUTOCRITIQUE.md](AUTOCRITIQUE.md) | Revue du code, objectifs atteints, critères de Bastien et Scapin |
| [DEPLOIEMENT.md](DEPLOIEMENT.md) | Données de démo et version web (Render) |
| [CHANGEMENTS.md](CHANGEMENTS.md) | Historique des premières corrections |
