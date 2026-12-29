import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/models/estado_conservacion.dart';
import '../../../data/models/senaletica.dart';
import '../../../shared/utils/error_mapper.dart';
import '../../../shared/widgets/state_views.dart';
import '../../../shared/widgets/status_badge.dart';
import '../senaletica_controller.dart';

/// Listado de señaléticas desde Cloud Firestore con buscador y filtros por estado (RF-29).
class SenaleticasListScreen extends StatefulWidget {
  const SenaleticasListScreen({super.key});

  @override
  State<SenaleticasListScreen> createState() => _SenaleticasListScreenState();
}

class _SenaleticasListScreenState extends State<SenaleticasListScreen> {
  final _searchController = TextEditingController();
  EstadoConservacion? _selectedEstado;
  String _query = '';
  int _streamSeed = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Senaletica> _applyFilters(List<Senaletica> items) {
    final q = _query.trim().toLowerCase();
    return items.where((s) {
      final matchesEstado =
          _selectedEstado == null || s.estadoActual == _selectedEstado;
      final matchesQuery = q.isEmpty ||
          s.codigoQR.toLowerCase().contains(q) ||
          s.nombre.toLowerCase().contains(q) ||
          s.ubicacionTexto.toLowerCase().contains(q) ||
          s.tipo.label.toLowerCase().contains(q);
      return matchesEstado && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<SenaleticaController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Señaléticas'),
        actions: [
          IconButton(
            tooltip: 'Escanear QR',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.scanner),
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.of(context).pushNamed(AppRoutes.crearSenaletica),
        icon: const Icon(Icons.add),
        label: const Text(
          'Nueva',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          // Barra de búsqueda y chips de filtro
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Buscar por código, nombre o ubicación...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Limpiar búsqueda',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Todas'),
                        selected: _selectedEstado == null,
                        onSelected: (_) => setState(() => _selectedEstado = null),
                      ),
                      const SizedBox(width: 8),
                      for (final estado in EstadoConservacion.values) ...[
                        ChoiceChip(
                          label: Text(estado.label),
                          selected: _selectedEstado == estado,
                          selectedColor: estado.backgroundColor,
                          onSelected: (_) => setState(() {
                            _selectedEstado =
                                _selectedEstado == estado ? null : estado;
                          }),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: StreamBuilder<List<Senaletica>>(
              key: ValueKey(_streamSeed),
              stream: controller.watchAll(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView(
                    message: 'Consultando señaléticas en Cloud Firestore...',
                  );
                }

                if (snapshot.hasError) {
                  return ErrorView(
                    message: ErrorMapper.toUserMessage(snapshot.error!),
                    onRetry: () => setState(() => _streamSeed++),
                  );
                }

                final allItems = snapshot.data ?? const <Senaletica>[];
                if (allItems.isEmpty) {
                  return EmptyView(
                    icon: Icons.signpost_outlined,
                    title: 'Sin señaléticas registradas',
                    message:
                        'Aún no hay activos en la base de datos. Crea la primera señalética desde terreno.',
                    actionLabel: 'Crear señalética',
                    onAction: () => Navigator.of(context)
                        .pushNamed(AppRoutes.crearSenaletica),
                  );
                }

                final filtered = _applyFilters(allItems);
                if (filtered.isEmpty) {
                  return EmptyView(
                    icon: Icons.search_off_rounded,
                    title: 'Sin coincidencias',
                    message:
                        'No encontramos señaléticas con el filtro o texto ingresado.',
                    actionLabel: 'Limpiar filtros',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedEstado = null;
                      });
                    },
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.senaleticaDetalle,
                            arguments: item,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: SenalVialColors.primary
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.codigoQR,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                        color: SenalVialColors.primary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  StatusBadge(
                                    estado: item.estadoActual,
                                    compact: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                item.nombre,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: SenalVialColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.category_outlined,
                                    size: 14,
                                    color: SenalVialColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.tipo.label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: SenalVialColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 14,
                                    color: SenalVialColors.textSecondary,
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      item.ubicacionTexto,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: SenalVialColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
