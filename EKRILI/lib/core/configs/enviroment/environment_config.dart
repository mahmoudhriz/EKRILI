import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  /// `DEMO_MODE=true` dans `assets/config/app.env` : l'application tourne sans serveur.
  static bool get demoMode =>
      dotenv.maybeGet('DEMO_MODE')?.trim().toLowerCase() == 'true';

  /// `FIREBASE=true` : annonces et réservations partagées via Firestore.
  static bool get firebaseActif =>
      dotenv.maybeGet('FIREBASE')?.trim().toLowerCase() == 'true';

  static String get apiBaseUrl =>
      dotenv.get('API_BASE_URL', fallback: 'http://10.0.2.2:8091/api');
  static String get apiBaseScooterUrl =>
      dotenv.get('API_SCOOTER_URL', fallback: 'http://10.0.2.2:8080/api');
  static String get apiPaymentUrl =>
      dotenv.get('API_PAYMENT_URL', fallback: 'http://10.0.2.2:8083/api');
  static String get socketBaseScooterUrl =>
      dotenv.get('WSS_SCOOTER_URL', fallback: 'ws://10.0.2.2:8080/api');
  static String get apiPromoService =>
      dotenv.get('API_PROMO_URL', fallback: 'http://10.0.2.2:8084/api');
}
