# Architecture d'EKRILI

Ce document explique comment l'application est construite, de l'écran jusqu'à la base de données.
Il sert de support à la vidéo 2 (démonstration technique).

## 1. Vue d'ensemble

EKRILI est une application Flutter reliée à trois services externes. Il n'y a **pas de serveur à nous** :
Firebase joue le rôle de backend (comptes + base de données), et les **règles de sécurité Firestore** jouent
le rôle du contrôle d'accès qu'un serveur ferait habituellement.

```mermaid
flowchart TB
  subgraph App["Application Flutter (téléphone)"]
    direction TB
    P["Présentation<br/>écrans, carte, profil"]
    L["Logique métier<br/>MarketplaceStore, AuthController"]
    D["Données<br/>PersistanceFirestore, ComptesFirestore, Hive"]
    P --> L --> D
  end
  P -->|tuiles de la carte| OSM["OpenStreetMap"]
  D -->|identité du téléphone| FA["Firebase Authentication"]
  D -->|lectures, écritures, écoute en direct| FS[("Cloud Firestore")]
  CI["GitHub Actions<br/>analyse, tests, APK, web"] -.->|construit| App
```

## 2. Les trois couches de l'application

Chaque fonctionnalité (`lib/features/<nom>/`) est rangée en couches. Une couche ne parle qu'à celle du dessous.

| Couche | Rôle | Fichiers principaux |
|---|---|---|
| **Présentation** | Ce que l'utilisateur voit. Aucun appel direct à Firebase. | `marketplace/presentation/screens/flow/*.dart` (un fichier par écran), `marketplace_home_screen.dart`, `auth/presentation/screens/` |
| **Logique métier** | Les règles des diagrammes de séquence. Testée sans écran. | `marketplace/data/marketplace_store.dart`, `auth/presentation/providers/auth_providers.dart` |
| **Domaine** | Les classes du diagramme de classes, sans Flutter ni Firebase. | `marketplace/domain/modeles.dart` (`Vehicule`, `Loueur`, `Reservation`, `Creneau`, `Contrat`…) |
| **Données** | Traduit chaque action en lecture ou écriture Firebase. | `marketplace/data/persistance_firestore.dart`, `core/firebase/comptes_firestore.dart` |

Outils : **Riverpod** (état des écrans), **GoRouter** (navigation), **GetIt + injectable** (création des services),
**Hive** (session gardée sur le téléphone), **flutter_map** (carte).

### Pourquoi un « store » ?
`MarketplaceStore` garde en mémoire les annonces, réservations et messages, et applique les règles
(un créneau pris est bloqué, un refus exige un motif, on ne réserve pas sa propre annonce…).
Les écrans l'écoutent avec `ListenableBuilder` : quand une réservation change sur un autre téléphone,
Firestore prévient le store, qui prévient l'écran, qui se redessine tout seul.

## 3. Le backend : Firebase

### Firebase Authentication
| Méthode | Usage |
|---|---|
| Anonyme | Au démarrage, chaque téléphone reçoit un identifiant (`uid`). Les règles Firestore l'utilisent pour savoir qui écrit. |
| Téléphone | Activée, avec un numéro de test pour les démos. Les vrais SMS sont la prochaine étape. |

### Cloud Firestore : les collections
Elles reprennent le diagramme de classes de l'Objectif 4.

| Collection | Classe | Contenu | Qui lit | Qui écrit |
|---|---|---|---|---|
| `utilisateurs/{uid}` | Utilisateur | nom, téléphone, e-mail, note | comptes connectés | la personne elle-même |
| `utilisateurs/{uid}/prive/identite` | — | CIN, date de naissance, genre | la personne seule | la personne seule |
| `cins/{cin}` | — | l'`uid` du titulaire | savoir si elle existe | une seule fois, à l'inscription |
| `vehicules/{id}` | Vehicule, Loueur | nom, type, prix, caution, quartier, adresse exacte, position, jours ouverts, `actif` | comptes connectés | le loueur (retrait : `actif = false`) |
| `reservations/{id}` | Reservation, EtatDesLieux, Contrat | véhicule, client, loueur, jour, créneau, statut, motif, remise, contrat, note | le client et le loueur | selon le statut (voir ci-dessous) |
| `creneaux/{vehicule_date_demi}` | Disponibilite | l'`id` de la réservation qui occupe la demi-journée | comptes connectés | création unique |
| `signalements/{id}` | — | réservation, véhicule, auteur, loueur, type, description, date | l'auteur et le loueur | l'auteur, une seule fois |

### Les règles de sécurité (`firebase/firestore.rules`)
Forfait gratuit Spark : pas de Cloud Functions. L'application écrit elle-même, et chaque écriture est vérifiée :

| Transition de la réservation | Qui | Condition |
|---|---|---|
| création → `enAttente` | client | `clientId` = son identifiant, créneau valide, prix entier positif |
| `enAttente` → `acceptee` | loueur | — |
| `enAttente` → `refusee` | loueur | motif non vide |
| `enAttente` ou `acceptee` → `annulee` | client | — |
| `acceptee` → `enCours` | loueur | après remise et contrat |
| `enCours` → `terminee` | client ou loueur | note de 1 à 5 |
| toute modification | — | client, loueur, véhicule, jour, créneau, prix et caution **ne changent jamais** |

**Un créneau ne peut pas être réservé deux fois.** Chaque demi-journée prise est un document de `creneaux`.
La règle n'autorise que sa *création* : si deux clients appuient en même temps, le second reçoit un refus de
Firestore, et l'application affiche « Ce créneau vient d'être réservé ».

**Une CIN ne peut servir qu'une fois**, pour la même raison : le document `cins/{cin}` ne peut être créé qu'une fois.

## 4. Les API utilisées

| API | Rôle | Appels principaux |
|---|---|---|
| **Firebase Authentication** | identité de l'appareil | `signInAnonymously()` au démarrage |
| **Cloud Firestore** | base de données et temps réel | `get()` / `where().get()` (CIN, compte par téléphone), `batch().commit()` (création d'un compte, d'une réservation avec ses créneaux), `set(merge)` (changement de statut), `snapshots()` (écoute en direct des annonces, réservations et créneaux) |
| **OpenStreetMap** | fond de carte | `https://tile.openstreetmap.org/{z}/{x}/{y}.png` |
| Géolocalisation du téléphone | position de l'utilisateur | `Geolocator.getCurrentPosition()` (position de Tunis par défaut si refusée) |

L'application contient encore une couche REST héritée du gabarit de départ (`core/configs/services/api/`, adresses dans `app.env`).
Elle n'est pas utilisée quand `DEMO_MODE=true`, qui est le réglage livré.

## 5. Communication app ↔ backend : une réservation de bout en bout

```mermaid
sequenceDiagram
  actor C as Client
  participant E as Écran (reservation_creneau)
  participant S as MarketplaceStore
  participant P as PersistanceFirestore
  participant F as Cloud Firestore
  actor L as Loueur (autre téléphone)

  C->>E: choisit jour + créneau, confirme
  E->>S: demanderReservationEnLigne()
  S->>S: règles : créneau libre ? pas sa propre annonce ?
  S->>P: creerReservation()
  P->>F: batch : reservations/{id} + creneaux/{…}
  alt créneau déjà pris
    F-->>P: permission refusée
    P-->>E: « Ce créneau vient d'être réservé »
  else accepté
    F-->>P: OK
    E-->>C: écran « Demande envoyée »
    F-->>L: snapshots() : nouvelle demande
    L->>F: statut = acceptee
    F-->>S: snapshots() : réservation mise à jour
    S-->>C: message « Karim a accepté » + adresse exacte
  end
```

Trois mécanismes à retenir :
1. **Écriture groupée (`batch`)** : la réservation et ses créneaux sont écrits ensemble, ou pas du tout.
2. **Écoute en direct (`snapshots`)** : aucun téléphone ne redemande les données ; Firestore les pousse.
3. **Repli hors ligne** : si Firebase ne répond pas au démarrage, le store reste en mémoire et l'application continue.

## 6. Démarrage de l'application (`lib/main.dart`)

1. Chargement de la configuration (`assets/config/app.env`) et des services (GetIt).
2. `demarrerFirebase()` : connexion au projet, identité anonyme, branchement du store sur Firestore.
3. Ouverture de la session enregistrée (Hive).
4. Le routeur envoie vers l'accueil si l'utilisateur est connecté, sinon vers l'inscription.

## 7. Qualité et intégration continue

`.github/workflows/build.yml` s'exécute à chaque pull request et à chaque fusion dans `main` :

| Étape | Commande |
|---|---|
| Analyse du code | `flutter analyze` |
| Tests (26) | `flutter test` |
| APK Android | `flutter build apk --release` (clé fixe du projet) |
| Version web | `flutter build web` |

Les tests (`test/`) couvrent les règles des séquences 2, 3 et 4, la synchronisation entre téléphones,
le refus d'une CIN déjà inscrite et l'écran de choix du créneau.

## 8. Limites connues
- Le code SMS est celui de la démonstration ; l'identité Firebase est liée au téléphone, pas encore au numéro.
- Pour la démo, n'importe quel compte peut jouer le rôle des loueurs de démonstration (Karim, Cycles Ennasr).
- L'adresse exacte est stockée dans l'annonce ; l'application ne l'affiche qu'après acceptation.
- Envoi du contrat par e-mail et notifications push : demandent des Cloud Functions (forfait Blaze).
