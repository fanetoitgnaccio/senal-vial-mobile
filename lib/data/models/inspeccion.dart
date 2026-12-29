import 'package:cloud_firestore/cloud_firestore.dart';
import 'estado_conservacion.dart';

/// Modelo de dominio para un registro en la colección `inspecciones`.
class Inspeccion {
  const Inspeccion({
    required this.id,
    required this.senaleticaId,
    required this.tecnicoUid,
    this.tecnicoEmail,
    required this.fechaHora,
    required this.estadoConservacion,
    required this.observacion,
    this.recomendacion = '',
    this.fotoPath,
    this.fotoUrl,
    this.latitud,
    this.longitud,
  });

  final String id;
  final String senaleticaId;
  final String tecnicoUid;
  final String? tecnicoEmail;
  final DateTime fechaHora;
  final EstadoConservacion estadoConservacion;
  final String observacion;
  final String recomendacion;
  final String? fotoPath;
  final String? fotoUrl;
  final double? latitud;
  final double? longitud;

  bool get tieneFoto => (fotoUrl != null && fotoUrl!.trim().isNotEmpty);

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'senaleticaId': senaleticaId,
      'tecnicoUid': tecnicoUid,
      'tecnicoEmail': tecnicoEmail,
      'fechaHora': Timestamp.fromDate(fechaHora),
      'estadoConservacion': estadoConservacion.label,
      'observacion': observacion,
      'recomendacion': recomendacion,
      'fotoPath': fotoPath,
      'fotoUrl': fotoUrl,
      'latitud': latitud,
      'longitud': longitud,
    };
  }

  factory Inspeccion.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return Inspeccion(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : (documentId ?? ''),
      senaleticaId: (map['senaleticaId'] as String?)?.trim() ?? '',
      tecnicoUid: (map['tecnicoUid'] as String?) ?? '',
      tecnicoEmail: map['tecnicoEmail'] as String?,
      fechaHora: _parseDate(map['fechaHora']) ?? DateTime.now(),
      estadoConservacion:
          EstadoConservacion.fromString(map['estadoConservacion'] as String?),
      observacion: (map['observacion'] as String?)?.trim() ?? '',
      recomendacion: (map['recomendacion'] as String?)?.trim() ?? '',
      fotoPath: map['fotoPath'] as String?,
      fotoUrl: map['fotoUrl'] as String?,
      latitud: (map['latitud'] as num?)?.toDouble(),
      longitud: (map['longitud'] as num?)?.toDouble(),
    );
  }

  factory Inspeccion.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return Inspeccion.fromMap(data, documentId: doc.id);
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}
