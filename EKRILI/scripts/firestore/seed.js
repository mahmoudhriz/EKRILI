// Remplit Cloud Firestore avec les données de démonstration d'EKRILI.
// Utilisation (dans scripts/firestore) :
//   1. npm install
//   2. Windows PowerShell : $env:GOOGLE_APPLICATION_CREDENTIALS="C:\chemin\cle-ekrili.json"
//      macOS / Linux      : export GOOGLE_APPLICATION_CREDENTIALS=~/cle-ekrili.json
//   3. npm run seed
// La clé du compte de service ne doit JAMAIS aller sur GitHub.
const admin = require("firebase-admin");
const donnees = require("../../firebase/seed/donnees.json");

admin.initializeApp({ credential: admin.credential.applicationDefault() });
const db = admin.firestore();
const ts = (iso) => admin.firestore.Timestamp.fromDate(new Date(iso));

async function main() {
  const batch = db.batch();

  for (const [uid, u] of Object.entries(donnees.utilisateurs)) {
    batch.set(db.doc(`utilisateurs/${uid}`), { ...u, dateInscription: ts(u.dateInscription) });
  }

  for (const [id, v] of Object.entries(donnees.vehicules)) {
    batch.set(db.doc(`vehicules/${id}`), v);
    // Adresse exacte : à part, donnée au client seulement après l'acceptation.
    batch.set(db.doc(`vehicules/${id}/prive/adresse`), { adresseExacte: donnees.adressesExactes[id] });
    // Créneaux des 7 prochains jours : matin et après-midi disponibles.
    for (let j = 0; j < 7; j++) {
      const jour = new Date(Date.now() + j * 86400000).toISOString().slice(0, 10);
      for (const periode of ["matin", "apresMidi"]) {
        batch.set(db.doc(`vehicules/${id}/disponibilites/${jour}_${periode}`), { date: jour, periode, etat: "disponible" });
      }
    }
  }

  for (const [id, r] of Object.entries(donnees.reservations)) {
    batch.set(db.doc(`reservations/${id}`), { ...r, dateDemande: ts(r.dateDemande) });
  }

  await batch.commit();
  console.log("Base EKRILI remplie :",
    Object.keys(donnees.utilisateurs).length, "utilisateurs,",
    Object.keys(donnees.vehicules).length, "véhicules,",
    Object.keys(donnees.reservations).length, "réservation.");
}

main().catch((e) => { console.error(e); process.exit(1); });
