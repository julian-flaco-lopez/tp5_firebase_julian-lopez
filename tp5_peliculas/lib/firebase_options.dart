// Configuración de Firebase para el proyecto tp5-peliculas.
// Datos de las apps registradas en la consola de Firebase:
//  - Web:     "Peliculas Web"
//  - Android: "Peliculas Android" (com.example.tp5_peliculas)
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Esta app está configurada para Android y web. '
          'Para otra plataforma corré `flutterfire configure --project=tp5-peliculas`.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAdS7r-eaIWrYaoK9clGekOECJYiUyGqWY',
    appId: '1:712682962706:web:a7206bcc1e8f7fa34cfdcb',
    messagingSenderId: '712682962706',
    projectId: 'tp5-peliculas',
    authDomain: 'tp5-peliculas.firebaseapp.com',
    storageBucket: 'tp5-peliculas.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCufveka8ss5OOrCpIMOW2EGSQgSv9MHKc',
    appId: '1:712682962706:android:2f7cf48c9deb905d4cfdcb',
    messagingSenderId: '712682962706',
    projectId: 'tp5-peliculas',
    storageBucket: 'tp5-peliculas.firebasestorage.app',
  );
}
