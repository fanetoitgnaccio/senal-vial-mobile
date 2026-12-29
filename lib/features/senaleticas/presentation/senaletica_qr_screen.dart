import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../app/theme.dart';
import '../../../data/models/senaletica.dart';
import '../../../data/services/qr_export_service.dart';
import '../../../shared/utils/error_mapper.dart';

/// Pantalla de generación, visualización y descarga/impresión del código QR (RF-41, RF-42).
class SenaleticaQrScreen extends StatefulWidget {
  const SenaleticaQrScreen({super.key, required this.senaletica});

  final Senaletica senaletica;

  @override
  State<SenaleticaQrScreen> createState() => _SenaleticaQrScreenState();
}

class _SenaleticaQrScreenState extends State<SenaleticaQrScreen> {
  bool _busy = false;

  Future<void> _sharePng() async {
    setState(() => _busy = true);
    try {
      await QrExportService.shareQrPng(widget.senaletica);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo exportar PNG: ${ErrorMapper.toUserMessage(e)}'),
            backgroundColor: SenalVialColors.estadoMalo,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _printPdf() async {
    setState(() => _busy = true);
    try {
      await QrExportService.printQrPdf(widget.senaletica);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo generar PDF: ${ErrorMapper.toUserMessage(e)}'),
            backgroundColor: SenalVialColors.estadoMalo,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.senaletica;

    return Scaffold(
      appBar: AppBar(title: Text('Etiqueta QR · ${s.codigoQR}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(
                        color: SenalVialColors.primary,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(13),
                        ),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            'SEÑAL VIAL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.4,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Identificación técnica sin datos personales',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(height: 5, color: SenalVialColors.secondary),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: SenalVialColors.border),
                            ),
                            child: QrImageView(
                              data: s.codigoQR,
                              version: QrVersions.auto,
                              size: 220,
                              errorCorrectionLevel: QrErrorCorrectLevel.H,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: SenalVialColors.primary,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: SenalVialColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.codigoQR,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: SenalVialColors.primary,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.nombre,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: SenalVialColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${s.tipo.label} · ${s.ubicacionTexto}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: SenalVialColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _busy ? null : _sharePng,
                icon: const Icon(Icons.download_rounded),
                label: Text(_busy ? 'Generando...' : 'Descargar / Compartir PNG'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : _printPdf,
                icon: const Icon(Icons.print_rounded),
                label: const Text('Imprimir / Guardar PDF'),
              ),
              const SizedBox(height: 14),
              const Text(
                'El código QR contiene exclusivamente el identificador técnico del activo para proteger la privacidad.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: SenalVialColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
