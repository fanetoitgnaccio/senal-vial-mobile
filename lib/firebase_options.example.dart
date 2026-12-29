// Plantilla de ejemplo SIN credenciales reales.
// Para ejecutar con tu proyecto Firebase, corre:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// Esto generará `lib/firebase_options.dart`, que está ignorado por .gitignore.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptionsExample {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REEMPLAZAR_CON_TU_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'tu-proyecto-firebase-id',
    storageBucket: 'tu-proyecto-firebase-id.firebasestorage.app',
  );
}
