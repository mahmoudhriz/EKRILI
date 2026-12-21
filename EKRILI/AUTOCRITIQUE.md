# EKRILI : autocritique du code et objectifs

Revue faite le 6 décembre 2026 sur `main` (commit 3a5af58), avant les corrections de ce lot.

## 1. Ce qui n'allait pas

L'application **ressemblait** au prototype de l'Objectif 3, mais le parcours était surtout une suite d'écrans figés.

| Problème constaté | Conséquence pour l'utilisateur |
|---|---|
| Le modèle était `Scooter` (flotte de trottinettes du template), pas le `Vehicule` du diagramme de classes | Les filtres « Vélos électriques » et « Magasins » étaient toujours vides ; tous les véhicules affichaient « Karim M. » et les mêmes prix |
| « Envoyer la demande » ne créait aucune réservation | Rien n'était enregistré, le créneau restait libre, aucune liste « Mes réservations » |
| Le créneau « Matin » était grisé en dur | Le cas A1 (créneau déjà réservé) n'était pas réellement géré |
| « Accepter » / « Refuser » côté loueur sans effet réel | Le refus n'avait pas de motif, l'adresse n'était jamais révélée (séquence 3) |
| Remise, contrat et retour : textes en dur (« Salma », « Mar. 24 nov. ») | La séquence 4 n'était pas réalisée : pas de CIN vérifiée, pas de contrat numéroté, pas de note enregistrée |
| Aucune vérification « CIN déjà inscrite » | Le diagramme de séquence 1 corrigé (`chercherUtilisateur(CIN)`) n'était pas codé |
| Les erreurs d'inscription n'étaient jamais affichées | Le bouton tournait puis s'arrêtait sans message (critère « gestion des erreurs » non respecté) |
| Scanner QR, portefeuille, trajet actif encore accessibles | Fonctions hors MVP héritées du template, absentes du cas d'utilisation |
| Bouton « Réservations » vers l'historique de trajets (API) | Erreur sans serveur |
| Notifications de démonstration du template | Messages sans rapport avec EKRILI |
| Repères de la carte sans prix, popup « SCAN » en anglais | Le prototype prévoyait le prix sur chaque repère |
| `applicationId = com.example.ekrili` | Refusé par le Play Store |

## 2. Ce qui a été corrigé

**Modèle (Objectif 4, diagramme de classes)** : `lib/features/marketplace/domain/modeles.dart`
- `Vehicule`, `Loueur` (particulier ou magasin), `Creneau`, `Reservation`, `EtatDesLieux`, `Contrat`, `MessageApp`.
- Mêmes identifiants et mêmes prix que `firebase/seed/donnees.json`.

**Logique métier** : `lib/features/marketplace/data/marketplace_store.dart`
- Séquence 2 : `demanderReservation` refuse un créneau qui chevauche une demande existante ; la journée bloque le matin et l'après-midi.
- Séquence 3 : `accepter` révèle l'adresse exacte ; `refuser` exige un motif ; `annuler` libère le créneau.
- Séquence 4 : `enregistrerRemise` exige 4 photos, la CIN vérifiée et les espèces reçues ; `signerContrat` passe la location « En cours » et adresse le contrat aux deux parties ; `terminer` enregistre la note.
- Chaque étape envoie un message (`envoyerMessage`) au client ou au loueur.

**Écrans**
- Carte : prix sur chaque repère, violet pour les magasins ; un appui ouvre la fiche.
- Liste : filtres Trottinettes / Vélos / Magasins fonctionnels, filtrage par date (jours ouverts par le loueur).
- Réservation : 7 jours, créneaux pris grisés avec « Déjà réservé », jours fermés marqués « Fermé ».
- Nouveaux écrans « Mes réservations » (statut en couleur **et** en texte) et « Messages ».
- Suivi de demande : frise mise à jour en direct, annulation avec confirmation.
- Espace loueur : vraies demandes, refus avec motif (suggestions + texte libre), remises à venir, calendrier de la semaine par véhicule.
- Remise : 4 photos horodatées + check-list ; contrat complet lisible, code SMS vérifié, signature, envoi aux deux parties.
- Publication d'annonce : type, prix, caution, quartier et jours réellement enregistrés, avec contrôles de cohérence.

**Inscription** : CIN déjà inscrite refusée avant l'envoi du SMS (en démo : `12345678`), et toutes les erreurs s'affichent.

**Hors périmètre retiré de l'interface** : scanner QR, portefeuille, trajet actif (le code reste, il n'est plus accessible).

**Android** : `applicationId = tn.supcom.ekrili`.

**Tests** : `test/marketplace_store_test.dart` (12 tests sur les séquences 2, 3 et 4) et un test CIN dans `test/mode_demo_test.dart`.

## 3. Objectifs : atteints ou non

| Objectif | Exigence | État |
|---|---|---|
| 1 | Bonnes pratiques Android, interface ergonomique | Atteint : permissions, nom EKRILI, identifiant d'application, interface en français |
| 1 | Connexion à des serveurs par API (cartes, messages) | Partiel : carte OpenStreetMap réelle ; messages internes à l'application ; FCM et email passent par Firebase (préparé dans `firebase/`, à brancher) |
| 1 | Débogage | Atteint : intégration continue GitHub Actions (analyse, tests, APK, web) |
| 2 | MVP | Atteint : chercher, réserver, accepter/refuser, remise avec contrat, retour et note |
| 3 | Cas d'utilisation | Atteint : tous les cas du MVP sont codés, y compris les scénarios A1, A2 et A3 |
| 3 | Critères de Bastien et Scapin | Atteint, voir la section 4 |
| 4 | Diagramme de classes | Atteint : `modeles.dart` |
| 4 | Diagrammes de séquence 1 à 4 (version corrigée) | Atteint en mode démo ; avec Firebase, les mêmes appels deviennent des Cloud Functions |

## 4. Critères de Bastien et Scapin dans le code

| Critère | Où dans le code |
|---|---|
| Guidage | Prix sur les repères, frise de suivi, étapes « 1 sur 2 » de la remise, compteur « Il reste N éléments » |
| Charge de travail | Code SMS au lieu d'un mot de passe, total en espèces calculé, motifs de refus proposés |
| Contrôle explicite | Confirmation avant d'envoyer, d'annuler ; signature + code pour le contrat |
| Adaptabilité | Filtres par type, magasin, date ; le loueur choisit ses jours |
| Gestion des erreurs | Messages sous les champs, erreurs d'inscription affichées, code SMS faux signalé, créneau pris expliqué |
| Homogénéité | Mêmes composants (`_RentalPage`, boutons, cartes) sur tous les écrans |
| Signifiance des codes | Statut en couleur et en texte, cyan particulier / violet magasin, « Déjà réservé », « Fermé » |
| Compatibilité | +216, CIN à 8 chiffres, DT, espèces, français |

## 5. Backend Firebase (branché le 6 décembre 2026)

Projet Firebase `ekrili-supcom`, forfait gratuit Spark, base Firestore en `europe-west1`.

| Élément | État |
|---|---|
| Connexion de l'application (Android) | `lib/firebase_options.dart` + `android/app/google-services.json` |
| Identité de chaque téléphone | Firebase Auth anonyme (les règles exigent un utilisateur connecté) |
| Réservations partagées entre téléphones | `reservations/{id}`, écoutées en direct (`PersistanceFirestore`) |
| Un créneau ne peut pas être pris deux fois | `creneaux/{vehicule_date_demi}` : document créé une seule fois, refusé ensuite par les règles |
| Annonces publiées | `vehicules/{id}`, visibles par tous les comptes connectés |
| Règles de sécurité | `firebase/firestore.rules`, publiées dans la console |
| Connexion par téléphone (SMS) | Activée dans Firebase, numéro de test `+216 98 123 456` / code `123456` ; l'écran d'inscription utilise encore le code démo |

Sans réseau, ou sur la version web, l'application continue en mémoire comme avant.

## 6. Ce qui reste

1. **Inscription par vrai SMS** avec Firebase Auth (l'activation est faite ; il faut l'empreinte SHA-1 de la clé de signature et remplacer le code démo dans l'écran d'inscription).
2. **Envoi réel de l'email du contrat et des notifications push** : Cloud Functions, donc forfait Blaze.
3. **Adresse exacte** : elle est stockée dans l'annonce ; l'application ne l'affiche qu'après acceptation, mais un compte connecté pourrait la lire dans la base. À déplacer dans la réservation acceptée.
4. **Caution** : 150 DT dans le code, 100 DT sur le prototype. À trancher en équipe (`TarifsDemo.caution`).
5. **Publication Play Store** : clé de signature de release.
