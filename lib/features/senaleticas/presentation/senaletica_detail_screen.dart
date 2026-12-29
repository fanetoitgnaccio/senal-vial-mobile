import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/models/senaletica.dart';
import '../../../data/repositories/senaletica_repository.dart';
import '../../../shared/utils/date_formatter.dart';
import '../../../shared/utils/error_mapper.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../inspecciones/presentation/historial_inspecciones_widget.dart';

/// Ficha completa de una señalética con acceso a QR, nueva inspección e historial (RF-29, RF-44, RF-45).
class SenaleticaDetailScreen extends StatefulWidget {
  const SenaleticaDetailScreen({
    super.key,
    required this.initialSenaletica,
  });

  final Senaletica initialSenaletica;

  @override
  State<SenaleticaDetailScreen> createState() => _SenaleticaDetailScreenState();
}

class _SenaleticaDetailScreenState extends State<SenaleticaDetailScreen> {
  late Senaletica _senaletica;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _senaletica = widget.initialSenaletica;
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      final updated = await context
          .read<SenaleticaRepository>()
          .getById(_senaletica.id);
      if (updated != null && mounted) {
        setState(() => _senaletica = updated);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorMapper.toUserMessage(e)),
            backgroundColor: SenalVialColors.estadoMalo,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _goToNewInspection() async {
    await Navigator.of(context).pushNamed(
      AppRoutes.crearInspeccion,
      arguments: _senaletica,
    );
    if (mounted) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_senaletica.codigoQR),
        actions: [
          IconButton(
            tooltip: 'Ver y descargar QR',
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.senaleticaQr,
                arguments: _senaletica,
              );
            },
            icon: const Icon(Icons.qr_code_2_rounded),
          ),
          IconButton(
            tooltip: 'Actualizar ficha',
            onPressed: _refreshing ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _refreshing
          ? const LoadingView(message: 'Actualizando ficha...')
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  _senaletica.nombre,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: SenalVialColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              StatusBadge(estado: _senaletica.estadoActual),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: Icons.qr_code_rounded,
                            label: 'Código QR',
                            value: _senaletica.codigoQR,
                          ),
                          _InfoRow(
                            icon: Icons.category_outlined,
                            label: 'Tipo',
                            value: _senaletica.tipo.label,
                          ),
                          _InfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Ubicación',
                            value: _senaletica.ubicacionTexto,
                          ),
                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Instalación',
                            value: DateFormatter.formatDate(
                              _senaletica.fechaInstalacion,
                            ),
                          ),
                          if (_senaletica.descripcion.isNotEmpty) ...[
                            const Divider(height: 22),
                            const Text(
                              'Descripción técnica',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: SenalVialColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _senaletica.descripcion,
                              style: const TextStyle(
                                fontSize: 14,
                                color: SenalVialColors.textPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.senaleticaQr,
                              arguments: _senaletica,
                            );
                          },
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: const Text('Ver / Bajar QR'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _goToNewInspection,
                          icon: const Icon(Icons.add_task_rounded),
                          label: const Text('Inspeccionar'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Historial de Inspecciones',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: SenalVialColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ordenado de más reciente a más antigua.',
                    style: TextStyle(
                      fontSize: 12,
                      color: SenalVialColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  HistorialInspeccionesWidget(
                    senaleticaId: _senaletica.id,
                    onCreateFirst: _goToNewInspection,
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: SenalVialColors.textSecondary),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: SenalVialColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: SenalVialColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
