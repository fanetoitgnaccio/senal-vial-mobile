import 'package:flutter_test/flutter_test.dart';
import 'package:senal_vial_mobile/shared/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts valid emails', () {
      expect(Validators.email('josecortes17ke@gmail.com'), isNull);
      expect(Validators.email('tecnico.terreno@senal-vial.cl'), isNull);
    });

    test('rejects invalid or empty emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('correo-invalido'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('requires minimum 6 chars', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.codigoQR', () {
    test('accepts standard SIG-XXXX format without personal data', () {
      expect(Validators.codigoQR('SIG-0001'), isNull);
      expect(Validators.codigoQR('sig-ab12'), isNull);
      expect(Validators.codigoQR('SIG-2026A1'), isNull);
    });

    test('rejects malformed or empty QR codes', () {
      expect(Validators.codigoQR(''), isNotNull);
      expect(Validators.codigoQR('ABC-1234'), isNotNull);
      expect(Validators.codigoQR('SIG-12'), isNotNull);
      expect(Validators.codigoQR('josecortes@gmail.com'), isNotNull);
    });
  });

  group('Validators.observacion', () {
    test('enforces technical observation length', () {
      expect(Validators.observacion('ok'), isNotNull);
      expect(Validators.observacion('Reflectante en buen estado'), isNull);
    });
  });
}
