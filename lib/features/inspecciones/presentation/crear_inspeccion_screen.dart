import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/models/estado_conservacion.dart';
import '../../../data/models/senaletica.dart';
import '../../../shared/utils/validators.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/auth_controller.dart';
import '../inspeccion_controller.dart';

/// Formulario de registro de inspección con cámara real y conservación controlada
/// (RF-31, RF-32, RF-34, RF-35, RF-37).
class CrearInspeccionScreen extends StatefulWidget {
  const CrearInspeccionScreen({super.key, required this.senaletica});

  final Senaletica senaletica;

  @override
  State<CrearInspeccionScreen> createState() => _CrearInspeccionScreenState();
}

class _CrearInspeccionScreenState extends State<CrearInspeccionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _observacionController = TextEditingController();
  final _recomendacionController = TextEditingController();
  final _imagePicker = ImagePicker();

  late EstadoConservacion _estadoSeleccionado;
  File? _fotoFile;
  String? _fotoError;

  @override
  void initState() {
    super.initState();
    _estadoSeleccionado = widget.senaletica.estadoActual;
  }

  @override
  void dispose() {
    _observacionController.dispose();
    _recomendacionController.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    setState(() => _fotoError = null);

    final permission = await Permission.camera.request();
    if (!mounted) return;

    if (!permission.isGranted) {
      setState(() {
        _fotoError =
            'Permiso de cámara denegado. Habilítalo en Ajustes para capturar la evidencia fotográfica.';
      });
      final open = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Permiso de cámara'),
          content: const Text(
            'Señal Vial necesita acceso a la cámara para tomar la fotografía real de la inspección.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Abrir Ajustes'),
            ),
          ],
        ),
      );
      if (open == true) {
        await openAppSettings();
      }
      return;
    }

    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() {
          _fotoFile = File(picked.path);
          _fotoError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _fotoError =
              'No fue posible abrir la cámara del dispositivo. Verifica permisos o disponibilidad.';
        });
      }
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (_fotoFile == null) {
      setState(() {
        _fotoError =
            'Debes capturar una fotografía real con la cámara antes de guardar la inspección.';
      });
      return;
    }

    final auth = context.read<AuthController>();
    final controller = context.read<InspeccionController>();

    final created = await controller.submitInspection(
      senaleticaId: widget.senaletica.id,
      tecnicoUid: auth.userUid,
      tecnicoEmail: auth.userEmail,
      estadoConservacion: _estadoSeleccionado,
      observacion: _observacionController.text,
      recomendacion: _recomendacionController.text,
      fotoFile: _fotoFile,
    );

    if (!mounted) return;
    if (created != null) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.confirmacionInspeccion,
        arguments: <String, dynamic>{
          'senaletica': widget.senaletica.copyWith(
            estadoActual: _estadoSeleccionado,
          ),
          'inspeccion': created,
        },
      );
    } else if (controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage!),
          backgroundColor: SenalVialColors.estadoMalo,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<InspeccionController>().isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Inspección')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Resumen de señalética asociada
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.senaletica.codigoQR,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: SenalVialColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.senaletica.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.senaletica.ubicacionTexto,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: SenalVialColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          estado: widget.senaletica.estadoActual,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Selector controlado de conservación (RF-35)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estado de conservación *',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: SenalVialColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Selecciona el estado observado en terreno.',
                          style: TextStyle(
                            fontSize: 12,
                            color: SenalVialColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final estado in EstadoConservacion.values) ...[
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: estado == EstadoConservacion.malo
                                        ? 0
                                        : 8,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: isSubmitting
                                        ? null
                                        : () => setState(
                                              () => _estadoSeleccionado = estado,
                                            ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _estadoSeleccionado == estado
                                            ? estado.backgroundColor
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _estadoSeleccionado == estado
                                              ? estado.color
                                              : SenalVialColors.border,
                                          width: _estadoSeleccionado == estado
                                              ? 2
                                              : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            estado.icon,
                                            color: estado.color,
                                            size: 22,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            estado.label,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                              color: estado.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _observacionController,
                          maxLines: 3,
                          enabled: !isSubmitting,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Observaciones técnicas *',
                            hintText:
                                'Ej. Reflectante levemente desgastado en esquina superior derecha.',
                            alignLabelWithHint: true,
                          ),
                          validator: Validators.observacion,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _recomendacionController,
                          maxLines: 2,
                          enabled: !isSubmitting,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Recomendación (opcional)',
                            hintText: 'Ej. Programar limpieza en próxima ruta.',
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Captura fotográfica real con cámara (RF-31, RF-32)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Evidencia fotográfica *',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: SenalVialColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Usa la cámara real del dispositivo. Se almacena en Firebase Storage.',
                          style: TextStyle(
                            fontSize: 12,
                            color: SenalVialColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_fotoFile != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _fotoFile!,
                              height: 220,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: isSubmitting ? null : _capturePhoto,
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Repetir fotografía'),
                          ),
                        ] else ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: isSubmitting ? null : _capturePhoto,
                            child: Container(
                              height: 150,
                              decoration: BoxDecoration(
                                color: SenalVialColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _fotoError != null
                                      ? SenalVialColors.estadoMalo
                                      : SenalVialColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 40,
                                    color: SenalVialColors.primary,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Tomar fotografía con la cámara',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: SenalVialColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (_fotoError != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _fotoError!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: SenalVialColors.estadoMalo,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: isSubmitting ? null : _submit,
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    isSubmitting
                        ? 'Subiendo foto y guardando...'
                        : 'Guardar inspección',
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
