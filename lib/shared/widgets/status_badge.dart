import 'package:flutter/material.dart';
import '../../data/models/estado_conservacion.dart';

/// Badge accesible para mostrar el estado de conservación controlado.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.estado,
    this.compact = false,
  });

  final EstadoConservacion estado;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Estado de conservación: ${estado.label}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: estado.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: estado.color.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(estado.icon, size: compact ? 14 : 16, color: estado.color),
            const SizedBox(width: 4),
            Text(
              estado.label.toUpperCase(),
              style: TextStyle(
                color: estado.color,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
