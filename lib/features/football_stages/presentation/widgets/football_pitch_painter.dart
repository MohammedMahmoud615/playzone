import 'dart:math' as math;

import 'package:flutter/material.dart';

class FootballPitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final grassPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF20A84D),
          Color(0xFF08712D),
          Color(0xFF15923C),
          Color(0xFF075B29),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, grassPaint);

    for (int i = 0; i < 8; i++) {
      final paint = Paint()
        ..color = i.isEven
            ? Colors.white.withValues(alpha: 0.035)
            : Colors.black.withValues(alpha: 0.035);

      canvas.drawRect(
        Rect.fromLTWH(
          size.width * i / 8,
          0,
          size.width / 8,
          size.height,
        ),
        paint,
      );
    }

    final fieldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final margin = size.width * 0.045;

    canvas.drawRect(
      Rect.fromLTWH(
        margin,
        margin,
        size.width - margin * 2,
        size.height - margin * 2,
      ),
      fieldPaint,
    );

    canvas.drawLine(
      Offset(size.width / 2, margin),
      Offset(size.width / 2, size.height - margin),
      fieldPaint,
    );

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.15,
      fieldPaint,
    );

    final boxWidth = size.width * 0.14;
    final boxHeight = size.height * 0.17;

    canvas.drawRect(
      Rect.fromLTWH(
        margin,
        size.height / 2 - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      fieldPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        size.width - margin - boxWidth,
        size.height / 2 - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      fieldPaint,
    );

  final trackRect = Rect.fromLTWH(
  size.width * 0.10,  // المسافة من اليسار
  size.height * 0.20,
  size.width * 0.80,  // العرض بين الأطراف
  size.height * 0.60,
);

    final track = RRect.fromRectAndRadius(
  trackRect,
  Radius.circular(size.height * 0.24),
);

    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF1687FF).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.105
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF04245E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.078,
    );

    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF0875FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.060,
    );

    final dashedPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final path = Path()..addRRect(track);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = math.min(distance + 7, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), dashedPaint);
        distance += 15;
      }
    }
  }

  @override
  bool shouldRepaint(covariant FootballPitchPainter oldDelegate) => false;
}
