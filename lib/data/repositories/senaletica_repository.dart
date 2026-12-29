import 'package:cloud_firestore/cloud_firestore.dart';
import '../../shared/utils/error_mapper.dart';
import '../models/estado_conservacion.dart';
import '../models/senaletica.dart';
import '../models/tipo_senaletica.dart';

/// Repositorio de acceso a la colección `senaleticas` en Cloud Firestore (RF-29, RF-30, RF-44).
class SenaleticaRepository {
  SenaleticaRepository({this._firestore});

  FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ??= FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('senaleticas');

  /// Obtiene en tiempo real el listado de señaléticas activas.
  Stream<List<Senaletica>> watchAll() {
    return _col.orderBy('codigoQR').snapshots().map(
          (snap) => snap.docs
              .map(Senaletica.fromFirestore)
              .where((s) => s.activa)
              .toList(),
        );
  }

  /// Obtiene una señalética puntual por ID de documento.
  Future<Senaletica?> getById(String id) async {
    try {
      final doc = await _col.doc(id.trim()).get();
      if (!doc.exists) return null;
      return Senaletica.fromFirestore(doc);
    } catch (e) {
      throw AppException(ErrorMapper.toUserMessage(e));
    }
  }

  /// Resuelve una señalética a partir de un código QR escaneado (RF-33 / RF-43 / RF-44).
  /// Busca primero por coincidencia exacta de `codigoQR` y luego por ID de documento.
  Future<Senaletica?> findByQrCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) return null;

    try {
      final query = await _col
          .where('codigoQR', isEqualTo: code)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final found = Senaletica.fromFirestore(query.docs.first);
        return found.activa ? found : null;
      }

      // Fallback por si el ID del documento coincide directamente con el QR
      final byId = await _col.doc(code).get();
      if (byId.exists) {
        final found = Senaletica.fromFirestore(byId);
        return found.activa ? found : null;
      }

      return null;
    } catch (e) {
      throw AppException(ErrorMapper.toUserMessage(e));
    }
  }

  /// Crea una nueva señalética verificando previamente que su código QR no esté duplicado (RF-30).
  Future<Senaletica> create({
    required String codigoQR,
    required String nombre,
    required TipoSenaletica tipo,
    required String descripcion,
    required String ubicacionTexto,
    required EstadoConservacion estadoActual,
    DateTime? fechaInstalacion,
    required String createdByUid,
    String? createdByEmail,
  }) async {
    final normalizedCode = codigoQR.trim().toUpperCase();

    try {
      final existing = await _col
          .where('codigoQR', isEqualTo: normalizedCode)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        throw AppException(
          'Ya existe una señalética registrada con el código $normalizedCode.',
        );
      }

      final docRef = _col.doc(normalizedCode);
      final model = Senaletica(
        id: docRef.id,
        codigoQR: normalizedCode,
        nombre: nombre.trim(),
        tipo: tipo,
        descripcion: descripcion.trim(),
        ubicacionTexto: ubicacionTexto.trim(),
        estadoActual: estadoActual,
        fechaInstalacion: fechaInstalacion,
        activa: true,
        createdByUid: createdByUid,
        createdByEmail: createdByEmail,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await docRef.set(model.toMap(useServerTimestamp: true));
      return model;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(ErrorMapper.toUserMessage(e));
    }
  }

  /// Sugiere el siguiente código correlativo disponible en formato `SIG-0001`.
  Future<String> suggestNextQrCode() async {
    try {
      final snap = await _col.get();
      int maxNumber = 0;
      final reg = RegExp(r'^SIG-(\d+)$');
      for (final doc in snap.docs) {
        final code = (doc.data()['codigoQR'] as String?)?.toUpperCase() ?? '';
        final match = reg.firstMatch(code);
        if (match != null) {
          final parsed = int.tryParse(match.group(1) ?? '');
          if (parsed != null && parsed > maxNumber) {
            maxNumber = parsed;
          }
        }
      }
      final next = maxNumber + 1;
      return 'SIG-${next.toString().padLeft(4, '0')}';
    } catch (_) {
      return 'SIG-0001';
    }
  }
}
