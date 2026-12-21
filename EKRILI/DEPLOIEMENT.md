# Mettre EKRILI en ligne : Firebase et Render

> Le projet Firebase `ekrili-supcom` existe déjà et l'application y est branchée (forfait gratuit Spark, sans Cloud Functions).
> Ce guide sert à le refaire ailleurs, à remplir la base avec des données de démo, ou à publier la version web.

Ce guide va dans l'ordre : d'abord la base de données (Firebase), ensuite le site web (Render).
Les deux sont gratuits pour un projet étudiant.

## 1. La base de données Firebase

### Ce qu'elle contient

La base suit le diagramme de classes de l'Objectif 4 :

| Collection | Classe du diagramme | Qui peut lire | Qui peut écrire |
|---|---|---|---|
| `utilisateurs/{uid}` | Utilisateur, ProfilMagasin | tout utilisateur connecté | la personne elle-même |
| `utilisateurs/{uid}/prive/identite` | la CIN | la personne seule | la personne, une seule fois |
| `cins/{cin}` | recherche de la CIN (séquence 1 corrigée) | savoir si une CIN existe, sans liste | à l'inscription |
| `vehicules/{id}` | Vehicule, Emplacement | utilisateurs connectés | le loueur du véhicule |
| `vehicules/{id}/disponibilites/{jour_periode}` | Disponibilite | utilisateurs connectés | le loueur (ouvrir, fermer) |
| `reservations/{id}` | Reservation, ÉtatDesLieux, Contrat | le client et le loueur | le client (créer, annuler, noter) et le loueur (accepter, refuser, remise, contrat), contrôlés par les règles |
| `creneaux/{vehicule_date_demi}` | Disponibilite | utilisateurs connectés | création unique : un créneau ne peut pas être pris deux fois |
| `avis/{id}` | Avis | utilisateurs connectés | l'auteur, note de 1 à 5 |
| `notifications/{id}` | Notification | le destinataire | le destinataire, pour la marquer lue |

Les règles sont dans `firebase/firestore.rules`, les index dans `firebase/firestore.indexes.json`,
les règles des photos et des contrats dans `firebase/storage.rules`.

### Créer le projet (une seule personne de l'équipe, environ 15 minutes)

1. Aller sur https://console.firebase.google.com, puis **Ajouter un projet**, nom `ekrili-supcom`.
   Si Firebase propose un autre identifiant, le recopier dans `.firebaserc`.
2. **Build → Firestore Database → Créer une base**, en mode production, région `europe-west1`.
3. **Build → Authentication → Commencer**, puis activer **Téléphone**.
   Dans « Numéros de téléphone pour les tests », ajouter `+216 98 123 456` avec le code `123456` :
   la démo marche alors sans envoyer de vrai SMS.
4. **Build → Storage → Commencer** (même région).
5. Ajouter les autres membres : **Paramètres du projet → Utilisateurs et autorisations**.

### Envoyer les règles et les index

```
npm install -g firebase-tools
firebase login
firebase deploy --only firestore:rules,firestore:indexes,storage
```

### Remplir la base avec les données de démo

1. **Paramètres du projet → Comptes de service → Générer une nouvelle clé privée**.
   Enregistrer le fichier **en dehors du dossier du projet**, par exemple `C:\cles\cle-ekrili.json`.
   Cette clé donne tous les droits : elle ne doit jamais aller sur GitHub.
2. Dans le dossier `scripts/firestore` :

```
npm install
$env:GOOGLE_APPLICATION_CREDENTIALS="C:\cles\cle-ekrili.json"   # Windows PowerShell
npm run seed
```

Résultat : 3 utilisateurs, 4 véhicules avec leurs créneaux des 7 prochains jours, et une réservation en attente.

### Brancher l'application

C'est fait : `lib/firebase_options.dart` et `android/app/google-services.json` pointent vers `ekrili-supcom`,
et `assets/config/app.env` contient `FIREBASE=true`. Le détail est dans [ARCHITECTURE.md](ARCHITECTURE.md).

## 2. Le site web sur Render

L'application est publiée en version web, en **mode démo**. Tout le monde peut l'ouvrir avec un lien,
même sans serveur.

1. Créer un compte sur https://render.com avec GitHub.
2. **New → Blueprint**, puis choisir le dépôt `EKRILI`. Render lit `render.yaml` et crée le site `ekrili`.
3. Premier déploiement : environ 10 minutes, parce que Render télécharge Flutter. Les suivants sont plus rapides.
4. Le lien ressemble à `https://ekrili.onrender.com`. Chaque push sur `main` remet le site à jour.

Pour couper le mode démo : dans Render, **Environment → DEMO_MODE = false**, puis redéployer.

Si le déploiement échoue, ouvrir **Logs** dans Render et envoyer les dernières lignes.
