import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/motion.dart';
import '../core/theme.dart';

/// Maskot awan putih berwajah dengan animasi idle melayang, berkedip, dan mood dinamis.
class MascotAwan extends StatefulWidget {
  const MascotAwan({
    super.key,
    this.size = 120,
    this.mood = 'happy',
  });

  final double size;

  /// Pilihan mood: `happy`, `wave`, `mask`, `sad`, `sleep`.
  final String mood;

  @override
  State<MascotAwan> createState() => _MascotAwanState();
}

class _MascotAwanState extends State<MascotAwan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleCtrl;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size * 0.85,
      child: AnimatedSwitcher(
        duration: AppMotion.medium,
        switchInCurve: AppMotion.enterCurve,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: CustomPaint(
          key: ValueKey(widget.mood),
          size: Size(widget.size, widget.size * 0.85),
          painter: _MascotPainter(
            mood: widget.mood,
            animation: _idleCtrl,
          ),
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.mood,
    required this.animation,
  }) : super(repaint: animation);

  final String mood;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = animation.value;

    // Gerak melayang naik-turun ±4 px (siklus 3 detik, kurva sinus)
    final floatWave = math.sin(t * 4 * math.pi);
    final dy = floatWave * 4.0;
    final shadowScale = 1.0 - floatWave * 0.08;

    // 1. Bayangan elips di bawah awan mengecil-membesar mengikuti ketinggian
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.91),
        width: w * 0.56 * shadowScale,
        height: h * 0.11 * shadowScale,
      ),
      Paint()..color = AppColors.ink.withValues(alpha: 0.10),
    );

    canvas.save();
    canvas.translate(0, dy);

    // 2. Badan awan
    final cloudPath = _buildCloudPath(w, h);
    canvas.drawPath(
      cloudPath,
      Paint()
        ..color = const Color(0xFFCFE6FB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(3.0, w * 0.035)
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(cloudPath, Paint()..color = AppColors.white);

    // 3. Lengan melambai bolak-balik untuk mood 'wave'
    if (mood == 'wave') {
      final waveAngle = math.sin(t * 6 * math.pi) * 0.25;
      final pivot = Offset(w * 0.77, h * 0.52);
      final armLen = w * 0.26;
      final baseAngle = -0.82 + waveAngle;
      final end = Offset(
        pivot.dx + armLen * math.cos(baseAngle),
        pivot.dy + armLen * math.sin(baseAngle),
      );
      canvas.drawLine(
        pivot,
        end,
        Paint()
          ..color = const Color(0xFFCFE6FB)
          ..strokeWidth = w * 0.11
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        pivot,
        end,
        Paint()
          ..color = AppColors.white
          ..strokeWidth = w * 0.085
          ..strokeCap = StrokeCap.round,
      );
    }

    // 4. Pipi pink transparan
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF9EB5).withValues(alpha: 0.60);
    canvas.drawCircle(Offset(w * 0.31, h * 0.59), w * 0.048, cheekPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.59), w * 0.048, cheekPaint);

    // 5. Mata (berkedip singkat tiap beberapa detik)
    final isBlinking = (t > 0.46 && t < 0.49) || (t > 0.95 && t < 0.98);
    if (mood == 'sleep' || isBlinking) {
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
      final eyePaint = Paint()..color = AppColors.ink;
      canvas.drawCircle(Offset(w * 0.39, h * 0.50), w * 0.032, eyePaint);
      canvas.drawCircle(Offset(w * 0.61, h * 0.50), w * 0.032, eyePaint);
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
        // Air mata menetes pelan berulang
        final dropCycle = (t * 2.0) % 1.0;
        final dropY = h * 0.57 + Curves.easeInQuad.transform(dropCycle) * h * 0.14;
        final dropAlpha = 1.0 - Curves.easeInCubic.transform(dropCycle);
        canvas.drawCircle(
          Offset(w * 0.37, dropY),
          w * 0.024,
          Paint()..color = AppColors.blue.withValues(alpha: dropAlpha),
        );
      case 'sleep':
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.62),
          w * 0.026,
          mouthStroke,
        );
        _drawSleepZ(canvas, w, h, t);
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

    canvas.restore();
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

  void _drawSleepZ(Canvas canvas, double w, double h, double t) {
    void paintChar(String text, Offset baseOffset, double fontSize, double phaseShift) {
      final p = (t * 2.0 + phaseShift) % 1.0;
      final eased = Curves.easeOutCubic.transform(p);
      final alpha = (1.0 - p).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: AppColors.blue.withValues(alpha: alpha),
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, baseOffset + Offset(eased * 4, -eased * h * 0.16));
    }

    paintChar('z', Offset(w * 0.77, h * 0.24), w * 0.11, 0.0);
    paintChar('Z', Offset(w * 0.86, h * 0.12), w * 0.15, 0.45);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) {
    return oldDelegate.mood != mood;
  }
}
