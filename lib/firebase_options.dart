// Configuration du projet Firebase « ekrili-supcom ».
//
// Valeurs reprises de android/app/google-services.json. Elles ne sont pas
// secrètes : elles disent seulement à l'application quel projet utiliser.
// La sécurité vient des règles Firestore (firebase/firestore.rules).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  /// Options de la plateforme courante, ou `null` si Firebase n'est pas
  /// configuré pour elle (web, iOS) : l'application reste alors en mémoire.
  static FirebaseOptions? get currentPlatform {
    if (kIsWeb) return null;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      _ => null,
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCFO-l6zlHbS3n_DDQkyH9C5IxG7Fzs44U',
    appId: '1:683148687659:android:113617e5f891c378eced6e',
    messagingSenderId: '683148687659',
    projectId: 'ekrili-supcom',
    storageBucket: 'ekrili-supcom.firebasestorage.app',
  );
}
