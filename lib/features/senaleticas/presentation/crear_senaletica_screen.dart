import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/models/estado_conservacion.dart';
import '../../../data/models/tipo_senaletica.dart';
import '../../../shared/utils/date_formatter.dart';
import '../../../shared/utils/validators.dart';
import '../../auth/auth_controller.dart';
import '../senaletica_controller.dart';

/// Formulario validado para crear una nueva señalética desde terreno (RF-30, RF-41).
class CrearSenaleticaScreen extends StatefulWidget {
  const CrearSenaleticaScreen({super.key});

  @override
  State<CrearSenaleticaScreen> createState() => _CrearSenaleticaScreenState();
}

class _CrearSenaleticaScreenState extends State<CrearSenaleticaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();
  final _ubicacionController = TextEditingController();
  final _descripcionController = TextEditingController();

  TipoSenaletica _tipo = TipoSenaletica.reglamentaria;
  EstadoConservacion _estado = EstadoConservacion.bueno;
  DateTime? _fechaInstalacion = DateTime.now();
  bool _loadingSuggestion = false;

  @override
  void initState() {
    super.initState();
    _loadSuggestedCode();
  }

  Future<void> _loadSuggestedCode() async {
    setState(() => _loadingSuggestion = true);
    final code = await context.read<SenaleticaController>().suggestNextQrCode();
    if (!mounted) return;
    if (_codigoController.text.isEmpty) {
      _codigoController.text = code;
    }
    setState(() => _loadingSuggestion = false);
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nombreController.dispose();
    _ubicacionController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInstalacion ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      setState(() => _fechaInstalacion = picked);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final controller = context.read<SenaleticaController>();

    final created = await controller.create(
      codigoQR: _codigoController.text.trim().toUpperCase(),
      nombre: _nombreController.text.trim(),
      tipo: _tipo,
      descripcion: _descripcionController.text.trim(),
      ubicacionTexto: _ubicacionController.text.trim(),
      estadoActual: _estado,
      fechaInstalacion: _fechaInstalacion,
      createdByUid: auth.userUid,
      createdByEmail: auth.userEmail,
    );

    if (!mounted) return;
    if (created != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Señalética ${created.codigoQR} registrada en Firestore.'),
          backgroundColor: SenalVialColors.estadoBueno,
        ),
      );
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.senaleticaDetalle,
        arguments: created,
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
    final isSubmitting = context.watch<SenaleticaController>().isSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Señalética')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Registro desde Terreno',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: SenalVialColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'El código QR se genera automáticamente sin datos personales.',
                      style: TextStyle(
                        fontSize: 13,
                        color: SenalVialColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _codigoController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: 'Código único QR *',
                        hintText: 'SIG-0001',
                        prefixIcon: const Icon(Icons.qr_code_2_rounded),
                        suffixIcon: _loadingSuggestion
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : IconButton(
                                tooltip: 'Sugerir código disponible',
                                icon: const Icon(Icons.autorenew_rounded),
                                onPressed: _loadSuggestedCode,
                              ),
                      ),
                      validator: Validators.codigoQR,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Nombre o identificador *',
                        hintText: 'Ej. Pare Intersección Norte',
                        prefixIcon: Icon(Icons.signpost_outlined),
                      ),
                      validator: (v) =>
                          Validators.requiredText(v, fieldName: 'nombre'),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<TipoSenaletica>(
                      initialValue: _tipo,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de señalética *',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: TipoSenaletica.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _tipo = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<EstadoConservacion>(
                      initialValue: _estado,
                      decoration: const InputDecoration(
                        labelText: 'Estado de conservación inicial *',
                        prefixIcon: Icon(Icons.verified_outlined),
                      ),
                      items: EstadoConservacion.values
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(e.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _estado = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _ubicacionController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Ubicación textual *',
                        hintText: 'Ej. Av. Principal esq. Calle 3',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (v) =>
                          Validators.requiredText(v, fieldName: 'ubicación'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descripcionController,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Descripción técnica *',
                        hintText: 'Material, visibilidad, orientación o detalles...',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => Validators.requiredText(
                        v,
                        fieldName: 'descripción',
                        minLength: 5,
                        maxLength: 400,
                      ),
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Fecha de instalación (opcional)',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(
                          DateFormatter.formatDate(_fechaInstalacion),
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: isSubmitting ? null : _submit,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isSubmitting ? 'Guardando...' : 'Guardar señalética',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
