import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../shared/utils/error_mapper.dart';
import '../models/estado_conservacion.dart';
import '../models/inspeccion.dart';
import 'storage_repository.dart';

/// Repositorio de inspecciones y actualización atómica del estado de señalética (RF-34, RF-35, RF-37, RF-45).
class InspeccionRepository {
  InspeccionRepository({
    this._firestore,
    StorageRepository? storageRepository,
  }) : _storageRepository = storageRepository ?? StorageRepository();

  FirebaseFirestore? _firestore;
  final StorageRepository _storageRepository;

  FirebaseFirestore get _db => _firestore ??= FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('inspecciones');

  /// Lista el historial de inspecciones de una señalética ordenado de más reciente a más antigua (RF-45).
  Stream<List<Inspeccion>> watchBySenaletica(String senaleticaId) {
    return _col
        .where('senaleticaId', isEqualTo: senaleticaId)
        .orderBy('fechaHora', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Inspeccion.fromFirestore).toList());
  }

  /// Registra una inspección, sube su fotografía real (si existe) y actualiza `estadoActual`
  /// en la señalética correspondiente usando un `WriteBatch` atómico.
  Future<Inspeccion> createInspection({
    required String senaleticaId,
    required String tecnicoUid,
    String? tecnicoEmail,
    required EstadoConservacion estadoConservacion,
    required String observacion,
    String recomendacion = '',
    File? fotoFile,
  }) async {
    final docRef = _col.doc();
    final inspeccionId = docRef.id;
    String? fotoPath;
    String? fotoUrl;

    try {
      // 1. Subir fotografía primero a Storage para persistir su URL/ruta real en Firestore.
      if (fotoFile != null) {
        final upload = await _storageRepository.uploadInspectionPhoto(
          file: fotoFile,
          senaleticaId: senaleticaId,
          inspeccionId: inspeccionId,
          tecnicoUid: tecnicoUid,
        );
        fotoPath = upload.path;
        fotoUrl = upload.url;
      }

      // 2. Guardar inspección + actualizar estadoActual en la señalética en batch atómico.
      final now = DateTime.now();
      final inspeccion = Inspeccion(
        id: inspeccionId,
        senaleticaId: senaleticaId,
        tecnicoUid: tecnicoUid,
        tecnicoEmail: tecnicoEmail,
        fechaHora: now,
        estadoConservacion: estadoConservacion,
        observacion: observacion.trim(),
        recomendacion: recomendacion.trim(),
        fotoPath: fotoPath,
        fotoUrl: fotoUrl,
      );

      final batch = _db.batch();
      batch.set(docRef, inspeccion.toMap());
      batch.update(
        _db.collection('senaleticas').doc(senaleticaId),
        <String, dynamic>{
          'estadoActual': estadoConservacion.label,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
      await batch.commit();

      return inspeccion;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(ErrorMapper.toUserMessage(e));
    }
  }
}
