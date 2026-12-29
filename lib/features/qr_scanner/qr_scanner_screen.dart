import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../shared/utils/error_mapper.dart';
import '../../shared/widgets/state_views.dart';
import '../senaleticas/senaletica_controller.dart';

/// Escáner QR con cámara real, prevención de lecturas repetidas y manejo de permisos (RF-33, RF-43, RF-44).
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _checkingPermission = true;
  bool _hasPermission = false;
  bool _isProcessing = false;
  String? _statusError;
  String? _lastCode;
  DateTime? _lastScanAt;

  @override
  void initState() {
    super.initState();
    _ensureCameraPermission();
  }

  Future<void> _ensureCameraPermission() async {
    setState(() => _checkingPermission = true);
    final status = await Permission.camera.request();
    if (!mounted) return;
    setState(() {
      _hasPermission = status.isGranted;
      _checkingPermission = false;
    });
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final rawValue = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.trim().isNotEmpty, orElse: () => null);
    if (rawValue == null) return;

    final code = rawValue.trim().toUpperCase();
    final now = DateTime.now();

    // Cooldown anti-lectura repetida (evita consultar Firestore en cada frame)
    if (_lastCode == code &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!) < const Duration(seconds: 3)) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusError = null;
      _lastCode = code;
      _lastScanAt = now;
    });

    try {
      await _scannerController.stop();
      if (!mounted) return;
      final found = await context.read<SenaleticaController>().findByQrCode(code);
      if (!mounted) return;

      if (found == null) {
        setState(() {
          _isProcessing = false;
          _statusError =
              'No existe una señalética activa registrada para el código "$code".';
        });
        return;
      }

      await Navigator.of(context).pushReplacementNamed(
        AppRoutes.senaleticaDetalle,
        arguments: found,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusError = ErrorMapper.toUserMessage(e);
      });
    }
  }

  Future<void> _resumeScanning() async {
    setState(() {
      _statusError = null;
      _isProcessing = false;
      _lastCode = null;
      _lastScanAt = null;
    });
    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Código QR'),
        actions: [
          if (_hasPermission) ...[
            IconButton(
              tooltip: 'Linterna',
              icon: const Icon(Icons.flash_on_rounded),
              onPressed: () => _scannerController.toggleTorch(),
            ),
            IconButton(
              tooltip: 'Cambiar cámara',
              icon: const Icon(Icons.cameraswitch_rounded),
              onPressed: () => _scannerController.switchCamera(),
            ),
          ],
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_checkingPermission) {
      return const LoadingView(message: 'Verificando permiso de cámara...');
    }

    if (!_hasPermission) {
      return PermissionDeniedView(
        title: 'Permiso de cámara requerido',
        message:
            'Señal Vial necesita acceso a la cámara para leer códigos QR reales de las señaléticas.',
        onRetry: _ensureCameraPermission,
        onOpenSettings: openAppSettings,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _scannerController,
          onDetect: _onDetect,
          errorBuilder: (context, error) {
            return ErrorView(
              message:
                  'No fue posible iniciar la cámara (${error.errorCode.name}). Verifica que no esté siendo usada por otra app.',
              onRetry: _resumeScanning,
            );
          },
        ),
        // Marco guía central
        Center(
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: SenalVialColors.secondary,
                width: 4,
              ),
            ),
          ),
        ),
        // Panel superior informativo
        Positioned(
          top: 20,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: SenalVialColors.primary.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Apunta la cámara al código QR de la señalética (ej. SIG-0001).',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        // Estado de carga o error de código desconocido
        if (_isProcessing || _statusError != null)
          Positioned(
            bottom: 24,
            left: 18,
            right: 18,
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: _isProcessing
                    ? const Row(
                        children: [
                          CircularProgressIndicator(
                            color: SenalVialColors.primary,
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Consultando señalética en Cloud Firestore...',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.qr_code_2_rounded,
                                color: SenalVialColors.estadoMalo,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _statusError!,
                                  style: const TextStyle(
                                    color: SenalVialColors.estadoMalo,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _resumeScanning,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Escanear otro código'),
                          ),
                        ],
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
