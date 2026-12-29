import 'package:flutter/material.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/models/inspeccion.dart';
import '../../../data/models/senaletica.dart';
import '../../../shared/utils/date_formatter.dart';
import '../../../shared/widgets/status_badge.dart';

/// Pantalla de confirmación luego de persistir una inspección y fotografía en Firebase.
class InspeccionConfirmacionScreen extends StatelessWidget {
  const InspeccionConfirmacionScreen({
    super.key,
    required this.senaletica,
    required this.inspeccion,
  });

  final Senaletica senaletica;
  final Inspeccion inspeccion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspección Registrada'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const CircleAvatar(
                radius: 40,
                backgroundColor: SenalVialColors.estadoBuenoBg,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 50,
                  color: SenalVialColors.estadoBueno,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '¡Guardado en la nube!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: SenalVialColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'La inspección, la fotografía y el nuevo estado de conservación quedaron registrados en Firebase.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: SenalVialColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${senaletica.codigoQR} · ${senaletica.nombre}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: SenalVialColors.primary,
                              ),
                            ),
                          ),
                          StatusBadge(
                            estado: inspeccion.estadoConservacion,
                            compact: true,
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      _Row(
                        label: 'ID inspección',
                        value: inspeccion.id,
                      ),
                      _Row(
                        label: 'Fecha/Hora',
                        value: DateFormatter.formatDateTime(inspeccion.fechaHora),
                      ),
                      _Row(
                        label: 'Técnico',
                        value: inspeccion.tecnicoEmail ?? inspeccion.tecnicoUid,
                      ),
                      _Row(
                        label: 'Observación',
                        value: inspeccion.observacion,
                      ),
                      if (inspeccion.recomendacion.isNotEmpty)
                        _Row(
                          label: 'Recomendación',
                          value: inspeccion.recomendacion,
                        ),
                      if (inspeccion.fotoPath != null)
                        _Row(
                          label: 'Ruta Storage',
                          value: inspeccion.fotoPath!,
                        ),
                      if (inspeccion.tieneFoto) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            inspeccion.fotoUrl!,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              height: 80,
                              color: SenalVialColors.background,
                              alignment: Alignment.center,
                              child: const Text(
                                'Fotografía guardada (vista previa no disponible).',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.history_rounded),
                label: const Text('Volver a la ficha e historial'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.home,
                    (_) => false,
                  );
                },
                icon: const Icon(Icons.home_outlined),
                label: const Text('Ir al menú técnico'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: SenalVialColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SenalVialColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
