import 'package:firebase_auth/firebase_auth.dart';

/// Traduce excepciones técnicas de Firebase y red a mensajes comprensibles en español.
class ErrorMapper {
  ErrorMapper._();

  static String toUserMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'El correo electrónico no tiene un formato válido.';
        case 'user-disabled':
          return 'Esta cuenta ha sido deshabilitada. Contacta al administrador.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Credenciales inválidas. Revisa tu correo y contraseña.';
        case 'too-many-requests':
          return 'Demasiados intentos fallidos. Espera unos minutos antes de reintentar.';
        case 'network-request-failed':
          return 'Sin conexión a Internet. Verifica tu red y vuelve a intentar.';
        default:
          return 'No se pudo autenticar (${error.code}). Intenta nuevamente.';
      }
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
        case 'unauthorized':
          return 'No tienes permisos para realizar esta acción. Revisa tu sesión.';
        case 'unavailable':
        case 'deadline-exceeded':
          return 'No fue posible conectar con el servidor. Revisa tu conexión a Internet.';
        case 'not-found':
        case 'object-not-found':
          return 'El registro o archivo solicitado no existe en la nube.';
        case 'canceled':
          return 'La operación fue cancelada.';
        case 'quota-exceeded':
          return 'Se alcanzó el límite de cuota del servicio Firebase.';
        default:
          return 'Error en el servicio en la nube (${error.code}). Intenta nuevamente.';
      }
    }

    if (error is AppException) {
      return error.message;
    }

    final raw = error.toString();
    if (raw.contains('SocketException') || raw.contains('Network')) {
      return 'Sin conexión a Internet. Verifica tu red y vuelve a intentar.';
    }
    return 'Ocurrió un error inesperado. Intenta nuevamente.';
  }
}

/// Excepción de dominio para mostrar mensajes controlados directamente en la UI.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}
