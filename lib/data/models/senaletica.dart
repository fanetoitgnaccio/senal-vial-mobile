import 'package:cloud_firestore/cloud_firestore.dart';
import 'estado_conservacion.dart';
import 'tipo_senaletica.dart';

/// Modelo de dominio para un activo en la colección `senaleticas`.
class Senaletica {
  const Senaletica({
    required this.id,
    required this.codigoQR,
    required this.nombre,
    required this.tipo,
    required this.descripcion,
    required this.ubicacionTexto,
    required this.estadoActual,
    this.fechaInstalacion,
    this.activa = true,
    required this.createdByUid,
    this.createdByEmail,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String codigoQR;
  final String nombre;
  final TipoSenaletica tipo;
  final String descripcion;
  final String ubicacionTexto;
  final EstadoConservacion estadoActual;
  final DateTime? fechaInstalacion;
  final bool activa;
  final String createdByUid;
  final String? createdByEmail;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Senaletica copyWith({
    String? id,
    String? codigoQR,
    String? nombre,
    TipoSenaletica? tipo,
    String? descripcion,
    String? ubicacionTexto,
    EstadoConservacion? estadoActual,
    DateTime? fechaInstalacion,
    bool? activa,
    String? createdByUid,
    String? createdByEmail,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Senaletica(
      id: id ?? this.id,
      codigoQR: codigoQR ?? this.codigoQR,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      ubicacionTexto: ubicacionTexto ?? this.ubicacionTexto,
      estadoActual: estadoActual ?? this.estadoActual,
      fechaInstalacion: fechaInstalacion ?? this.fechaInstalacion,
      activa: activa ?? this.activa,
      createdByUid: createdByUid ?? this.createdByUid,
      createdByEmail: createdByEmail ?? this.createdByEmail,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool useServerTimestamp = false}) {
    return <String, dynamic>{
      'id': id,
      'codigoQR': codigoQR,
      'nombre': nombre,
      'tipo': tipo.label,
      'descripcion': descripcion,
      'ubicacionTexto': ubicacionTexto,
      'estadoActual': estadoActual.label,
      'fechaInstalacion': fechaInstalacion != null
          ? Timestamp.fromDate(fechaInstalacion!)
          : null,
      'activa': activa,
      'createdByUid': createdByUid,
      'createdByEmail': createdByEmail,
      'createdAt': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : (createdAt != null ? Timestamp.fromDate(createdAt!) : null),
      'updatedAt': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : (updatedAt != null ? Timestamp.fromDate(updatedAt!) : null),
    };
  }

  factory Senaletica.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return Senaletica(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : (documentId ?? ''),
      codigoQR: (map['codigoQR'] as String?)?.trim() ?? '',
      nombre: (map['nombre'] as String?)?.trim() ?? 'Señalética sin nombre',
      tipo: TipoSenaletica.fromString(map['tipo'] as String?),
      descripcion: (map['descripcion'] as String?)?.trim() ?? '',
      ubicacionTexto: (map['ubicacionTexto'] as String?)?.trim() ?? '',
      estadoActual: EstadoConservacion.fromString(map['estadoActual'] as String?),
      fechaInstalacion: _parseDate(map['fechaInstalacion']),
      activa: map['activa'] as bool? ?? true,
      createdByUid: (map['createdByUid'] as String?) ?? '',
      createdByEmail: map['createdByEmail'] as String?,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  factory Senaletica.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return Senaletica.fromMap(data, documentId: doc.id);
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
