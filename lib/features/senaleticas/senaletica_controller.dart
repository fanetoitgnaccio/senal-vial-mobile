import 'package:flutter/foundation.dart';
import '../../data/models/estado_conservacion.dart';
import '../../data/models/senaletica.dart';
import '../../data/models/tipo_senaletica.dart';
import '../../data/repositories/senaletica_repository.dart';
import '../../shared/utils/error_mapper.dart';

/// Controlador para operaciones de consulta y creación de señaléticas (RF-29, RF-30).
class SenaleticaController extends ChangeNotifier {
  SenaleticaController({SenaleticaRepository? repository})
      : _repository = repository ?? SenaleticaRepository();

  final SenaleticaRepository _repository;

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Stream<List<Senaletica>> watchAll() => _repository.watchAll();

  Future<String> suggestNextQrCode() => _repository.suggestNextQrCode();

  Future<Senaletica?> findByQrCode(String code) async {
    return _repository.findByQrCode(code);
  }

  Future<Senaletica?> create({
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
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.create(
        codigoQR: codigoQR,
        nombre: nombre,
        tipo: tipo,
        descripcion: descripcion,
        ubicacionTexto: ubicacionTexto,
        estadoActual: estadoActual,
        fechaInstalacion: fechaInstalacion,
        createdByUid: createdByUid,
        createdByEmail: createdByEmail,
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
