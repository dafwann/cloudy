import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Maskot awan putih berwajah dengan berbagai ekspresi mood.
class MascotAwan extends StatelessWidget {
  const MascotAwan({
    super.key,
    this.size = 120,
    this.mood = 'happy',
  });

  final double size;

  /// Pilihan mood: `happy`, `wave`, `mask`, `sad`, `sleep`.
  final String mood;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.85,
      child: CustomPaint(
        painter: _MascotPainter(mood: mood),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({required this.mood});

  final String mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Bayangan elips di bawah awan
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.91),
        width: w * 0.56,
        height: h * 0.11,
      ),
      Paint()..color = AppColors.ink.withValues(alpha: 0.10),
    );

    // 2. Badan awan (gabungan 3 lingkaran + dasar membulat)
    final cloudPath = _buildCloudPath(w, h);

    // Outline biru muda #CFE6FB
    canvas.drawPath(
      cloudPath,
      Paint()
        ..color = const Color(0xFFCFE6FB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.0, w * 0.035)
        ..strokeJoin = StrokeJoin.round,
    );
    // Isi putih bersih
    canvas.drawPath(cloudPath, Paint()..color = AppColors.white);

    // 3. Lengan melambai untuk mood 'wave'
    if (mood == 'wave') {
      final armPaint = Paint()
        ..color = AppColors.white
        ..strokeWidth = w * 0.085
        ..strokeCap = StrokeCap.round;
      final armBorder = Paint()
        ..color = const Color(0xFFCFE6FB)
        ..strokeWidth = w * 0.11
        ..strokeCap = StrokeCap.round;
      final start = Offset(w * 0.77, h * 0.52);
      final end = Offset(w * 0.94, h * 0.30);
      canvas.drawLine(start, end, armBorder);
      canvas.drawLine(start, end, armPaint);
    }

    // 4. Pipi pink transparan
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF9EB5).withValues(alpha: 0.60);
    canvas.drawCircle(Offset(w * 0.31, h * 0.59), w * 0.048, cheekPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.59), w * 0.048, cheekPaint);

    // 5. Mata
    final featurePaint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.fill;

    if (mood == 'sleep') {
      final closedEye = Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, w * 0.025)
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.38, h * 0.50),
          width: w * 0.10,
          height: h * 0.08,
        ),
        0.15,
        math.pi - 0.3,
        false,
        closedEye,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.62, h * 0.50),
          width: w * 0.10,
          height: h * 0.08,
        ),
        0.15,
        math.pi - 0.3,
        false,
        closedEye,
      );
    } else {
      canvas.drawCircle(Offset(w * 0.39, h * 0.50), w * 0.032, featurePaint);
      canvas.drawCircle(Offset(w * 0.61, h * 0.50), w * 0.032, featurePaint);
    }

    // 6. Mulut / masker / air mata / Zzz sesuai mood
    final mouthStroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, w * 0.025)
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case 'mask':
        _drawMask(canvas, w, h);
      case 'sad':
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.67),
            width: w * 0.14,
            height: h * 0.11,
          ),
          math.pi + 0.35,
          math.pi - 0.7,
          false,
          mouthStroke,
        );
        // Air mata biru di bawah mata kiri
        canvas.drawCircle(
          Offset(w * 0.37, h * 0.59),
          w * 0.024,
          Paint()..color = AppColors.blue,
        );
      case 'sleep':
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.62),
          w * 0.026,
          mouthStroke,
        );
        _drawSleepZ(canvas, w, h);
      case 'wave':
      case 'happy':
      default:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.56),
            width: w * 0.15,
            height: h * 0.13,
          ),
          0.25,
          math.pi - 0.5,
          false,
          mouthStroke,
        );
    }
  }

  Path _buildCloudPath(double w, double h) {
    final base = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(w * 0.14, h * 0.44, w * 0.86, h * 0.80),
          Radius.circular(h * 0.22),
        ),
      );
    final leftBump = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(w * 0.31, h * 0.48), radius: w * 0.17),
      );
    final topBump = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(w * 0.50, h * 0.35), radius: w * 0.22),
      );
    final rightBump = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(w * 0.69, h * 0.49), radius: w * 0.16),
      );

    var combined = Path.combine(PathOperation.union, base, leftBump);
    combined = Path.combine(PathOperation.union, combined, topBump);
    combined = Path.combine(PathOperation.union, combined, rightBump);
    return combined;
  }

  void _drawMask(Canvas canvas, double w, double h) {
    final strapPaint = Paint()
      ..color = AppColors.light
      ..strokeWidth = math.max(1.5, w * 0.018)
      ..strokeCap = StrokeCap.round;

    final maskRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.62),
        width: w * 0.26,
        height: h * 0.17,
      ),
      Radius.circular(w * 0.04),
    );

    canvas.drawLine(
      Offset(w * 0.37, h * 0.58),
      Offset(w * 0.27, h * 0.53),
      strapPaint,
    );
    canvas.drawLine(
      Offset(w * 0.63, h * 0.58),
      Offset(w * 0.73, h * 0.53),
      strapPaint,
    );

    canvas.drawRRect(maskRect, Paint()..color = const Color(0xFFF6FAFF));
    canvas.drawRRect(
      maskRect,
      Paint()
        ..color = AppColors.light
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, w * 0.015),
    );

    final pleatPaint = Paint()
      ..color = AppColors.light
      ..strokeWidth = math.max(1.0, w * 0.012);
    canvas.drawLine(
      Offset(w * 0.41, h * 0.60),
      Offset(w * 0.59, h * 0.60),
      pleatPaint,
    );
    canvas.drawLine(
      Offset(w * 0.41, h * 0.64),
      Offset(w * 0.59, h * 0.64),
      pleatPaint,
    );
  }

  void _drawSleepZ(Canvas canvas, double w, double h) {
    void paintChar(String text, Offset offset, double fontSize) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: AppColors.blue,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, offset);
    }

    paintChar('z', Offset(w * 0.77, h * 0.20), w * 0.11);
    paintChar('Z', Offset(w * 0.87, h * 0.04), w * 0.15);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) {
    return oldDelegate.mood != mood;
  }
}
