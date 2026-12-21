import 'package:flutter/material.dart';

/// Conditions d'utilisation et politique de confidentialité, affichées depuis
/// l'inscription et les paramètres (avant : les liens ne faisaient rien).
///
/// Version de projet étudiant : elle décrit ce que l'application fait
/// réellement, sans engagement juridique d'une société.
enum TexteLegal {
  conditions('Conditions d’utilisation', _conditions),
  confidentialite('Politique de confidentialité', _confidentialite);

  const TexteLegal(this.titre, this.contenu);
  final String titre;
  final String contenu;
}

Future<void> afficherTexteLegal(BuildContext context, TexteLegal texte) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height * .8,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
        children: [
          Text(
            texte.titre,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(texte.contenu, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('J’ai compris'),
            ),
          ),
        ],
      ),
    ),
  );
}

const _conditions = '''
EKRILI est un projet étudiant de SUP’COM : une application qui met en relation des personnes qui louent un vélo ou une trottinette électrique (loueurs, particuliers ou magasins) et des personnes qui veulent en louer (clients).

1. Compte. Un compte par personne, avec un numéro de téléphone et une CIN. Une même CIN ne peut ouvrir qu’un seul compte.

2. Réservation. Le client choisit un créneau (matin 8 h – 13 h, après-midi 13 h – 18 h ou journée 8 h – 18 h). Le loueur accepte ou refuse la demande. L’adresse exacte n’est communiquée qu’après acceptation.

3. Remise et paiement. À la remise, le loueur vérifie la CIN du client, fait l’état des lieux et reçoit en espèces le prix et la caution. Le contrat est signé dans l’application. EKRILI n’encaisse aucun paiement.

4. Retour. Le client rend le véhicule à l’heure prévue, dans l’état constaté à la remise. La caution lui est rendue au retour. Chacun peut noter l’autre.

5. Sécurité. Le client roule casqué, respecte le code de la route et signale tout incident dans l’application.

6. Responsabilité. Le contrat lie le loueur et le client. EKRILI fournit l’outil de mise en relation et ne loue pas lui-même de véhicule.
''';

const _confidentialite = '''
Données enregistrées :
• profil : nom, téléphone, e-mail ;
• CIN, date de naissance et genre : enregistrés à part, lisibles seulement par vous ;
• annonces : véhicule, prix, quartier, adresse exacte et position ;
• réservations : véhicule, créneau, montant, statut, état des lieux, contrat et note ;
• signalements faits pendant une location.

Qui voit quoi :
• le quartier d’une annonce est visible par tous ; l’adresse exacte seulement par le client dont la demande est acceptée ;
• une réservation est visible par le client et par le loueur concernés ;
• la CIN n’est jamais montrée aux autres utilisateurs.

Où : Google Firebase (Cloud Firestore, région europe-west1).

Position : utilisée sur votre téléphone pour montrer les véhicules proches et placer vos annonces. Votre position n’est pas suivie pendant une location.

Pour faire supprimer votre compte, écrivez aux responsables du projet.
''';
