import 'package:flutter_dotenv/flutter_dotenv.dart';

class ServiceConstants {
  /// Jeton Mapbox lu depuis le fichier .env (ne jamais le mettre en dur dans le code).
  static String get mapboxToken => dotenv.maybeGet('MAPBOX_TOKEN') ?? '';
}
