/// Données du mode démo : l'application tourne sans serveur.
///
/// Le mode démo s'active avec `DEMO_MODE=true` dans le fichier `assets/config/app.env`.
/// Les services d'authentification et de véhicules renvoient alors ces
/// réponses au lieu d'appeler l'API. Pour revenir au serveur, mettre
/// `DEMO_MODE=false`.
abstract final class DonneesDemo {
  /// Code SMS accepté en mode démo.
  static const String codeSms = '123456';

  static String _jeton(String telephone) => 'demo-token|$telephone';

  static String _telephoneDuJeton(String jeton) {
    final parties = jeton.split('|');
    return parties.length == 2 ? parties[1] : '+21698123456';
  }

  /// Réponse à l'envoi du code SMS (inscription et connexion).
  static Map<String, dynamic> codeEnvoye(String telephone) => {
        'status': 'success',
        'message': 'Code envoyé. Mode démo : le code est $codeSms.',
        'data': <String, dynamic>{'verificationId': 'demo-$telephone'},
      };

  /// Réponse à un code correct. Elle convient à la fois à l'inscription
  /// (token + user) et à la connexion (token + isNewUser).
  static Map<String, dynamic> codeVerifie(String telephone) => {
        'status': 'success',
        'message': 'Numéro vérifié',
        'data': <String, dynamic>{
          'token': _jeton(telephone),
          'isNewUser': false,
          'user': <String, dynamic>{
            'id': 'demo-$telephone',
            'isVerified': true,
            'phoneNumber': telephone,
          },
        },
      };

  /// CIN déjà inscrites. 12345678 sert à montrer le cas « compte existant »
  /// du diagramme de séquence 1 corrigé (chercherUtilisateur(CIN)).
  static final Set<String> _cinsInscrites = {'12345678'};

  static bool cinDejaInscrite(String cin) =>
      _cinsInscrites.contains(cin.trim());

  static void inscrireCin(String cin) => _cinsInscrites.add(cin.trim());

  static Map<String, dynamic> compteCree() => {
        'status': 'success',
        'message': 'Compte créé (mode démo)',
      };

  /// Profil renvoyé après une connexion en mode démo.
  static Map<String, dynamic> profil(String jeton) {
    final telephone = _telephoneDuJeton(jeton);
    return {
      'status': 'success',
      'data': <String, dynamic>{
        'id': 'demo-$telephone',
        'firstName': 'Salma',
        'lastName': 'Ben Ali',
        'email': 'salma.demo@ekrili.tn',
        'phoneNumber': telephone,
        'dateOfBirth': '2003-05-14T00:00:00.000Z',
        'gender': 'Femme',
        'location': 'Tunis',
        'walletBalance': 0,
        'isVerified': true,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      },
    };
  }

  /// Véhicules de démonstration, autour de Tunis, au format de l'API.
  static List<Map<String, dynamic>> vehicules() {
    final maintenant = DateTime.now().toUtc().toIso8601String();
    Map<String, dynamic> vehicule(
      String id,
      String nom,
      String position,
      String quartier,
      int batterie,
      String loueur,
    ) =>
        <String, dynamic>{
          'id': id,
          'name': nom,
          'location': position,
          'lastStation': quartier,
          'batteryLevel': batterie,
          'status': 'available',
          'createdAt': maintenant,
          'updatedAt': maintenant,
          'createdBy': loueur,
          'lastUpdatedBy': loueur,
        };

    return [
      vehicule('demo-1', 'Trottinette Xiaomi Mi 4', '36.8450, 10.2730',
          'Les Berges du Lac 2', 90, 'karim'),
      vehicule('demo-2', 'Vélo électrique urbain', '36.8620, 10.1640',
          'Ennasr', 75, 'cycles-ennasr'),
      vehicule('demo-3', 'Trottinette Ninebot E2', '36.8940, 10.1870',
          'En Nekhilet, Ariana', 82, 'karim'),
      vehicule('demo-4', 'Vélo pliant 36 V', '36.8665, 10.1950',
          'Ariana Ville', 64, 'cycles-ennasr'),
    ];
  }
}
