import 'package:firebase_core/firebase_core.dart';

/// Encapsula la inicialización segura de Firebase sin exponer secretos en el repositorio.
/// Si el proyecto aún no tiene `google-services.json` local, la app informa el estado
/// de configuración en lugar de cerrarse inesperadamente.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isReady = false;
  static String? _errorMessage;

  static bool get isReady => _isReady;
  static String? get errorMessage => _errorMessage;

  static Future<bool> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _isReady = true;
        _errorMessage = null;
        return true;
      }
      await Firebase.initializeApp();
      _isReady = true;
      _errorMessage = null;
      return true;
    } catch (e) {
      _isReady = false;
      _errorMessage =
          'Firebase no está configurado en este entorno. '
          'Agrega tu archivo android/app/google-services.json local '
          '(ver README.md) y vuelve a compilar.';
      return false;
    }
  }
}
