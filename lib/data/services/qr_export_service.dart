import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../models/senaletica.dart';

/// Servicio para generar, exportar como PNG/PDF y compartir/imprimir etiquetas QR (RF-41, RF-42).
/// El contenido codificado en el QR es exclusivamente el código técnico (ej. SIG-0001),
/// sin datos personales (RNF-08).
class QrExportService {
  QrExportService._();

  /// Renderiza una etiqueta PNG de alta resolución (QR + nombre + ubicación)
  /// y la guarda en un archivo temporal listo para compartir o guardar.
  static Future<File> generateQrLabelPng(Senaletica senaletica) async {
    const double width = 800;
    const double height = 980;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Fondo blanco
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, height),
      Paint()..color = Colors.white,
    );

    // Franja superior corporativa
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, width, 110),
      Paint()..color = const Color(0xFF0F2A44),
    );

    // Franja acento ámbar
    canvas.drawRect(
      const Rect.fromLTWH(0, 110, width, 12),
      Paint()..color = const Color(0xFFF5A623),
    );

    void drawCenteredText(
      String text,
      double y,
      double fontSize,
      FontWeight weight,
      Color color, {
      int maxLines = 1,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: weight,
          ),
        ),
        textAlign: TextAlign.center,
        maxLines: maxLines,
        ellipsis: '...',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: width - 80);
      tp.paint(canvas, Offset((width - tp.width) / 2, y));
    }

    drawCenteredText(
      'SEÑAL VIAL',
      30,
      40,
      FontWeight.w900,
      Colors.white,
    );

    // Renderizar QR centrado
    final qrPainter = QrPainter(
      data: senaletica.codigoQR,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.H,
      gapless: true,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: Color(0xFF0F2A44),
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: Color(0xFF17212B),
      ),
    );

    const double qrSize = 540;
    const double qrX = (width - qrSize) / 2;
    const double qrY = 175;

    // Marco suave alrededor del QR
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(qrX - 20, qrY - 20, qrSize + 40, qrSize + 40),
        const Radius.circular(18),
      ),
      Paint()
        ..color = const Color(0xFFD6DEE6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    canvas.save();
    canvas.translate(qrX, qrY);
    qrPainter.paint(canvas, const Size(qrSize, qrSize));
    canvas.restore();

    drawCenteredText(
      senaletica.codigoQR,
      760,
      54,
      FontWeight.w900,
      const Color(0xFF0F2A44),
    );
    drawCenteredText(
      senaletica.nombre,
      835,
      28,
      FontWeight.w700,
      const Color(0xFF17212B),
      maxLines: 2,
    );
    drawCenteredText(
      '${senaletica.tipo.label} · ${senaletica.ubicacionTexto}',
      895,
      22,
      FontWeight.w500,
      const Color(0xFF5A6776),
      maxLines: 2,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('No fue posible codificar la imagen PNG del QR.');
    }

    final dir = await getTemporaryDirectory();
    final safeCode =
        senaletica.codigoQR.replaceAll(RegExp(r'[^A-Za-z0-9\-_]'), '_');
    final file = File('${dir.path}/QR_$safeCode.png');
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return file;
  }

  /// Abre el diálogo nativo para guardar o compartir la imagen PNG de la etiqueta QR.
  static Future<void> shareQrPng(Senaletica senaletica) async {
    final file = await generateQrLabelPng(senaletica);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: 'Etiqueta QR Señal Vial — ${senaletica.codigoQR} (${senaletica.nombre})',
      ),
    );
  }

  /// Genera e inicia impresión / guardado como PDF de la etiqueta QR.
  static Future<void> printQrPdf(Senaletica senaletica) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColor.fromHex('#0F2A44'), width: 3),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 16),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#0F2A44'),
                    borderRadius: const pw.BorderRadius.vertical(
                      top: pw.Radius.circular(9),
                    ),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'SEÑAL VIAL',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Etiqueta de Identificación en Terreno',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(20),
                  child: pw.Column(
                    children: [
                      pw.BarcodeWidget(
                        barcode: pw.Barcode.qrCode(
                          errorCorrectLevel: pw.BarcodeQRCorrectionLevel.high,
                        ),
                        data: senaletica.codigoQR,
                        width: 210,
                        height: 210,
                        drawText: false,
                      ),
                      pw.SizedBox(height: 18),
                      pw.Text(
                        senaletica.codigoQR,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#0F2A44'),
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        senaletica.nombre,
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${senaletica.tipo.label} · ${senaletica.ubicacionTexto}',
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(
                          fontSize: 11,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 8),
                  color: PdfColor.fromHex('#F5A623'),
                  child: pw.Text(
                    'Escanear con la app Señal Vial para consultar e inspeccionar',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0F2A44'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      name: 'QR_${senaletica.codigoQR}.pdf',
      onLayout: (format) async => doc.save(),
    );
  }
}
