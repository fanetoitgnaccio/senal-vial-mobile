/// Validadores reutilizables con expresiones regulares para formularios.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  /// Formato estándar de código QR técnico sin datos personales (ej. SIG-0001).
  static final RegExp codigoQrRegex = RegExp(r'^SIG-[A-Z0-9]{4,8}$');

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) {
      return 'Ingresa tu correo electrónico.';
    }
    if (!_emailRegex.hasMatch(v)) {
      return 'El formato del correo no es válido.';
    }
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) {
      return 'Ingresa tu contraseña.';
    }
    if (v.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    return null;
  }

  static String? codigoQR(String? value) {
    final v = (value ?? '').trim().toUpperCase();
    if (v.isEmpty) {
      return 'Ingresa el código QR de la señalética.';
    }
    if (!codigoQrRegex.hasMatch(v)) {
      return 'Usa formato SIG-XXXX (4 a 8 letras o números, ej. SIG-0001).';
    }
    return null;
  }

  static bool isValidQrPayload(String? raw) {
    final v = (raw ?? '').trim().toUpperCase();
    return v.isNotEmpty && v.length <= 40;
  }

  static String? requiredText(
    String? value, {
    required String fieldName,
    int minLength = 3,
    int maxLength = 250,
  }) {
    final v = (value ?? '').trim();
    if (v.isEmpty) {
      return 'El campo $fieldName es obligatorio.';
    }
    if (v.length < minLength) {
      return '$fieldName debe tener al menos $minLength caracteres.';
    }
    if (v.length > maxLength) {
      return '$fieldName no puede superar $maxLength caracteres.';
    }
    return null;
  }

  static String? observacion(String? value) {
    return requiredText(
      value,
      fieldName: 'observación técnica',
      minLength: 5,
      maxLength: 500,
    );
  }
}
