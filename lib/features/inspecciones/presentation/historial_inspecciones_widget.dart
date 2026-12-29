import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme.dart';
import '../../../data/models/inspeccion.dart';
import '../../../shared/utils/date_formatter.dart';
import '../../../shared/utils/error_mapper.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_badge.dart';
import '../inspeccion_controller.dart';

/// Listado de inspecciones anteriores de una señalética, ordenadas de más reciente a más antigua (RF-45).
class HistorialInspeccionesWidget extends StatelessWidget {
  const HistorialInspeccionesWidget({
    super.key,
    required this.senaleticaId,
    required this.onCreateFirst,
  });

  final String senaleticaId;
  final VoidCallback onCreateFirst;

  void _showPhotoPreview(BuildContext context, Inspeccion insp) {
    if (!insp.tieneFoto) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(DateFormatter.formatDateTime(insp.fechaHora)),
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  tooltip: 'Cerrar',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            InteractiveViewer(
              child: Image.network(
                insp.fotoUrl!,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No fue posible cargar la fotografía.'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<InspeccionController>();

    return StreamBuilder<List<Inspeccion>>(
      stream: controller.watchBySenaletica(senaleticaId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: LoadingView(message: 'Cargando historial...'),
            ),
          );
        }

        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                ErrorMapper.toUserMessage(snapshot.error!),
                style: const TextStyle(color: SenalVialColors.estadoMalo),
              ),
            ),
          );
        }

        final items = snapshot.data ?? const <Inspeccion>[];
        if (items.isEmpty) {
          return Card(
            child: EmptyView(
              icon: Icons.assignment_outlined,
              title: 'Sin inspecciones previas',
              message:
                  'Aún no se han registrado inspecciones para esta señalética.',
              actionLabel: 'Registrar inspección',
              onAction: onCreateFirst,
            ),
          );
        }

        return Column(
          children: [
            for (final insp in items) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              DateFormatter.formatDateTime(insp.fechaHora),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: SenalVialColors.primary,
                              ),
                            ),
                          ),
                          StatusBadge(
                            estado: insp.estadoConservacion,
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 14,
                            color: SenalVialColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              insp.tecnicoEmail ?? insp.tecnicoUid,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: SenalVialColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        insp.observacion,
                        style: const TextStyle(
                          fontSize: 14,
                          color: SenalVialColors.textPrimary,
                        ),
                      ),
                      if (insp.recomendacion.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Recomendación: ${insp.recomendacion}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: SenalVialColors.textSecondary,
                          ),
                        ),
                      ],
                      if (insp.tieneFoto) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _showPhotoPreview(context, insp),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Image.network(
                                  insp.fotoUrl!,
                                  height: 140,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    height: 70,
                                    color: SenalVialColors.background,
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Evidencia no disponible',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.all(8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.zoom_in,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Ver foto',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}
