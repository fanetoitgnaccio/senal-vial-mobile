import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Taxonomía controlada para el estado de conservación de una señalética (RF-35).
enum EstadoConservacion {
  bueno('Bueno'),
  regular('Regular'),
  malo('Malo');

  const EstadoConservacion(this.label);

  final String label;

  Color get color {
    switch (this) {
      case EstadoConservacion.bueno:
        return SenalVialColors.estadoBueno;
      case EstadoConservacion.regular:
        return SenalVialColors.estadoRegular;
      case EstadoConservacion.malo:
        return SenalVialColors.estadoMalo;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case EstadoConservacion.bueno:
        return SenalVialColors.estadoBuenoBg;
      case EstadoConservacion.regular:
        return SenalVialColors.estadoRegularBg;
      case EstadoConservacion.malo:
        return SenalVialColors.estadoMaloBg;
    }
  }

  IconData get icon {
    switch (this) {
      case EstadoConservacion.bueno:
        return Icons.check_circle_outline;
      case EstadoConservacion.regular:
        return Icons.warning_amber_rounded;
      case EstadoConservacion.malo:
        return Icons.error_outline;
    }
  }

  static EstadoConservacion fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in EstadoConservacion.values) {
      if (value.label.toLowerCase() == normalized) {
        return value;
      }
    }
    return EstadoConservacion.regular;
  }
}
