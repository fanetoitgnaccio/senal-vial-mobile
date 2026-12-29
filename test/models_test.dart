import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senal_vial_mobile/data/models/estado_conservacion.dart';
import 'package:senal_vial_mobile/data/models/inspeccion.dart';
import 'package:senal_vial_mobile/data/models/senaletica.dart';
import 'package:senal_vial_mobile/data/models/tipo_senaletica.dart';

void main() {
  group('EstadoConservacion', () {
    test('parses valid values case-insensitively', () {
      expect(EstadoConservacion.fromString('Bueno'), EstadoConservacion.bueno);
      expect(
        EstadoConservacion.fromString('regular'),
        EstadoConservacion.regular,
      );
      expect(EstadoConservacion.fromString('MALO'), EstadoConservacion.malo);
    });

    test('falls back safely to regular on null or unknown value', () {
      expect(EstadoConservacion.fromString(null), EstadoConservacion.regular);
      expect(
        EstadoConservacion.fromString('Desconocido'),
        EstadoConservacion.regular,
      );
    });
  });

  group('Senaletica model', () {
    test('round-trips toMap and fromMap safely', () {
      final installDate = DateTime(2026, 3, 15, 10, 30);
      final model = Senaletica(
        id: 'SIG-0001',
        codigoQR: 'SIG-0001',
        nombre: 'Pare Intersección Norte',
        tipo: TipoSenaletica.reglamentaria,
        descripcion: 'Señal octogonal reflectante 75cm',
        ubicacionTexto: 'Av. Principal esq. Calle 3',
        estadoActual: EstadoConservacion.bueno,
        fechaInstalacion: installDate,
        activa: true,
        createdByUid: 'uid-123',
        createdByEmail: 'tecnico@senalvial.cl',
        createdAt: installDate,
        updatedAt: installDate,
      );

      final map = model.toMap();
      final decoded = Senaletica.fromMap(map, documentId: 'SIG-0001');

      expect(decoded.id, 'SIG-0001');
      expect(decoded.codigoQR, 'SIG-0001');
      expect(decoded.nombre, 'Pare Intersección Norte');
      expect(decoded.tipo, TipoSenaletica.reglamentaria);
      expect(decoded.estadoActual, EstadoConservacion.bueno);
      expect(decoded.fechaInstalacion, installDate);
      expect(decoded.activa, isTrue);
    });

    test('handles missing/null fields without crashing', () {
      final decoded = Senaletica.fromMap(<String, dynamic>{}, documentId: 'X1');
      expect(decoded.id, 'X1');
      expect(decoded.nombre, 'Señalética sin nombre');
      expect(decoded.tipo, TipoSenaletica.otra);
      expect(decoded.estadoActual, EstadoConservacion.regular);
      expect(decoded.activa, isTrue);
    });
  });

  group('Inspeccion model', () {
    test('serializes and deserializes with photo metadata', () {
      final now = DateTime(2026, 12, 29, 14, 20);
      final map = <String, dynamic>{
        'id': 'INSP-01',
        'senaleticaId': 'SIG-0001',
        'tecnicoUid': 'uid-abc',
        'tecnicoEmail': 'josecortes17ke@gmail.com',
        'fechaHora': Timestamp.fromDate(now),
        'estadoConservacion': 'Malo',
        'observacion': 'Poste inclinado y lámina doblada',
        'recomendacion': 'Reposición urgente',
        'fotoPath': 'inspecciones/SIG-0001/INSP-01.jpg',
        'fotoUrl': 'https://example.com/foto.jpg',
      };

      final insp = Inspeccion.fromMap(map);
      expect(insp.id, 'INSP-01');
      expect(insp.senaleticaId, 'SIG-0001');
      expect(insp.estadoConservacion, EstadoConservacion.malo);
      expect(insp.fechaHora, now);
      expect(insp.tieneFoto, isTrue);
      expect(insp.toMap()['estadoConservacion'], 'Malo');
    });
  });
}
