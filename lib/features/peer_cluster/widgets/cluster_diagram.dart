import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';

class ClusterDiagram extends StatelessWidget {
  const ClusterDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ClusterPainter(),
      size: const Size(double.infinity, 120),
    );
  }
}

class _ClusterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 6);
    final dashPaint = Paint()
      ..color = AppColors.creamDark
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final filledPaint = Paint()
      ..color = AppColors.amber
      ..style = PaintingStyle.fill;

    final mutedPaint = Paint()
      ..color = AppColors.slateMuted.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 14, filledPaint);
    canvas.drawCircle(
      center,
      14,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'You',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );

    final rng = Random(42);
    for (int i = 0; i < 6; i++) {
      final angle = (i / 6) * 2 * pi - pi / 2;
      final radius = 38.0 + rng.nextDouble() * 10;
      final pos = Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
      );

      final dashPath = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(pos.dx, pos.dy);
      canvas.drawPath(dashPath, dashPaint);

      canvas.drawCircle(pos, 8, mutedPaint);
      canvas.drawCircle(
        pos,
        8,
        Paint()
          ..color = AppColors.slateMuted.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      final dotPainter = TextPainter(
        text: TextSpan(
          text: '•',
          style: TextStyle(fontSize: 10, color: AppColors.slateMuted),
        ),
        textDirection: TextDirection.ltr,
      );
      dotPainter.layout();
      dotPainter.paint(
        canvas,
        pos - Offset(dotPainter.width / 2, dotPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
