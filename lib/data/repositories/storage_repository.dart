import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../shared/utils/error_mapper.dart';

class UploadedPhotoResult {
  const UploadedPhotoResult({required this.path, required this.url});
  final String path;
  final String url;
}

/// Repositorio para carga de evidencia fotográfica en Firebase Storage (RF-32).
class StorageRepository {
  StorageRepository({this._storage});

  FirebaseStorage? _storage;

  FirebaseStorage get _client => _storage ??= FirebaseStorage.instance;

  Future<UploadedPhotoResult> uploadInspectionPhoto({
    required File file,
    required String senaleticaId,
    required String inspeccionId,
    required String tecnicoUid,
  }) async {
    final path = 'inspecciones/$senaleticaId/$inspeccionId.jpg';
    try {
      final ref = _client.ref().child(path);
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: <String, String>{
          'senaleticaId': senaleticaId,
          'inspeccionId': inspeccionId,
          'tecnicoUid': tecnicoUid,
        },
      );
      final task = await ref.putFile(file, metadata);
      final url = await task.ref.getDownloadURL();
      return UploadedPhotoResult(path: path, url: url);
    } catch (e) {
      throw AppException(
        'No se pudo subir la fotografía: ${ErrorMapper.toUserMessage(e)}',
      );
    }
  }
}
