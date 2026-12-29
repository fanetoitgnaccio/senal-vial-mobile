import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Logotipo vectorial de la marca corporativa Señal Vial.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 72,
    this.showTitle = true,
    this.darkBackground = false,
  });

  final double size;
  final bool showTitle;
  final bool darkBackground;

  @override
  Widget build(BuildContext context) {
    final textColor = darkBackground ? Colors.white : SenalVialColors.primary;
    final subColor =
        darkBackground ? Colors.white70 : SenalVialColors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RoadSignLogoPainter(),
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: 12),
          Text(
            'SEÑAL VIAL',
            style: TextStyle(
              fontSize: size * 0.32,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Gestión e Inspección en Terreno',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: subColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _RoadSignLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Rombo exterior (borde azul seguridad)
    final outer = Path()
      ..moveTo(cx, h * 0.03)
      ..lineTo(w * 0.97, cy)
      ..lineTo(cx, h * 0.97)
      ..lineTo(w * 0.03, cy)
      ..close();

    final borderPaint = Paint()
      ..color = SenalVialColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawPath(outer, borderPaint);

    // Rombo interior ámbar vial
    final inner = Path()
      ..moveTo(cx, h * 0.12)
      ..lineTo(w * 0.88, cy)
      ..lineTo(cx, h * 0.88)
      ..lineTo(w * 0.12, cy)
      ..close();

    final fillPaint = Paint()
      ..color = SenalVialColors.secondary
      ..style = PaintingStyle.fill;
    canvas.drawPath(inner, fillPaint);

    // Borde fino oscuro interno
    final strokePaint = Paint()
      ..color = SenalVialColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(inner, strokePaint);

    // Poste/marca central estilizada de carretera + punto de verificación QR
    final roadPaint = Paint()
      ..color = SenalVialColors.primary
      ..style = PaintingStyle.fill;

    final leftBar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.34, w * 0.09, h * 0.34),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(leftBar, roadPaint);

    final checkPath = Path()
      ..moveTo(w * 0.49, h * 0.50)
      ..lineTo(w * 0.58, h * 0.60)
      ..lineTo(w * 0.72, h * 0.40);
    final checkPaint = Paint()
      ..color = SenalVialColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
