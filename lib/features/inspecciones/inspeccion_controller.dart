import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/models/estado_conservacion.dart';
import '../../data/models/inspeccion.dart';
import '../../data/repositories/inspeccion_repository.dart';
import '../../shared/utils/error_mapper.dart';

/// Controlador de inspecciones y consultas de historial (RF-31, RF-32, RF-34, RF-35, RF-37, RF-45).
class InspeccionController extends ChangeNotifier {
  InspeccionController({InspeccionRepository? repository})
      : _repository = repository ?? InspeccionRepository();

  final InspeccionRepository _repository;

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Stream<List<Inspeccion>> watchBySenaletica(String senaleticaId) {
    return _repository.watchBySenaletica(senaleticaId);
  }

  Future<Inspeccion?> submitInspection({
    required String senaleticaId,
    required String tecnicoUid,
    String? tecnicoEmail,
    required EstadoConservacion estadoConservacion,
    required String observacion,
    String recomendacion = '',
    File? fotoFile,
  }) async {
    if (_isSubmitting) return null;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.createInspection(
        senaleticaId: senaleticaId,
        tecnicoUid: tecnicoUid,
        tecnicoEmail: tecnicoEmail,
        estadoConservacion: estadoConservacion,
        observacion: observacion,
        recomendacion: recomendacion,
        fotoFile: fotoFile,
      );
      _isSubmitting = false;
      notifyListeners();
      return created;
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = ErrorMapper.toUserMessage(e);
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }
}
