import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/motion.dart';
import '../core/theme.dart';

/// Maskot awan putih berwajah tanpa anggota badan dengan ekspresi dinamis.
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
    // Siklus 10 detik: kelipatan pas untuk 2.5s (miring wave), 3.3s (napas/float), 5s (kedip).
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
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
    final t = animation.value; // 0..1 dalam 10 detik

    // Gerak melayang naik-turun ±4 px (siklus ~3.3 detik, kurva sinus)
    final floatWave = math.sin(t * 6 * math.pi);
    final dy = mood == 'sleep' ? floatWave * 3.0 : floatWave * 4.0;
    final shadowScale = 1.0 - floatWave * 0.08;

    // 1. Bayangan elips di bawah awan
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.91),
        width: w * 0.56 * shadowScale,
        height: h * 0.11 * shadowScale,
      ),
      Paint()..color = AppColors.ink.withValues(alpha: 0.10),
    );

    canvas.save();

    // Transformasi gerak badan sesuai mood (rotasi / getar / napas)
    var dx = 0.0;
    var angle = 0.0;
    var bodyScale = 1.0;

    if (mood == 'wave') {
      // Miring kiri-kanan pelan ±4° (~2.5 detik/siklus)
      angle = math.sin(t * 8 * math.pi) * (4.0 * math.pi / 180.0);
    } else if (mood == 'sad') {
      // Sedikit menunduk dan bergetar sangat halus
      angle = 0.035;
      dx = math.sin(t * 40 * math.pi) * 0.7;
    } else if (mood == 'sleep') {
      // Badan naik-turun sedikit seperti bernapas
      bodyScale = 1.0 + 0.025 * (0.5 + 0.5 * math.sin(t * 6 * math.pi));
    }

    canvas.translate(w * 0.50 + dx, h * 0.52 + dy);
    canvas.rotate(angle);
    canvas.scale(bodyScale);
    canvas.translate(-w * 0.50, -h * 0.52);

    // 2. Badan awan putih dengan outline biru muda #CFE6FB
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

    // 3. Pipi pink (berdenyut lembut pada mood wave)
    final cheekAlpha = mood == 'wave'
        ? 0.50 + 0.22 * (0.5 + 0.5 * math.sin(t * 8 * math.pi))
        : 0.60;
    final cheekRadius = mood == 'wave'
        ? w * (0.046 + 0.005 * (0.5 + 0.5 * math.sin(t * 8 * math.pi)))
        : w * 0.048;
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF9EB5).withValues(alpha: cheekAlpha);
    canvas.drawCircle(Offset(w * 0.31, h * 0.59), cheekRadius, cheekPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.59), cheekRadius, cheekPaint);

    // 4. Mata (berkedip tiap 3-5 detik)
    final isBlinking = (t > 0.32 && t < 0.345) || (t > 0.78 && t < 0.805);
    _drawEyes(canvas, w, h, isBlinking);

    // 5. Alis miring ke bawah khusus mood sad
    if (mood == 'sad') {
      final browPaint = Paint()
        ..color = AppColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, w * 0.022)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(w * 0.34, h * 0.43),
        Offset(w * 0.43, h * 0.40),
        browPaint,
      );
      canvas.drawLine(
        Offset(w * 0.66, h * 0.43),
        Offset(w * 0.57, h * 0.40),
        browPaint,
      );
    }

    // 6. Mulut / masker / air mata / Zzz sesuai mood
    final mouthStroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, w * 0.025)
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case 'wave':
        _drawOpenSmile(canvas, w, h);
      case 'mask':
        _drawMask(canvas, w, h, t);
      case 'sad':
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.68),
            width: w * 0.14,
            height: h * 0.11,
          ),
          math.pi + 0.35,
          math.pi - 0.7,
          false,
          mouthStroke,
        );
        _drawAlternatingTears(canvas, w, h, t);
      case 'sleep':
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.62),
          w * 0.024,
          mouthStroke,
        );
        _drawSleepZ(canvas, w, h, t);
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

  void _drawEyes(Canvas canvas, double w, double h, bool isBlinking) {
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
      return;
    }

    final eyePaint = Paint()..color = AppColors.ink;
    if (mood == 'mask') {
      // Mata sedikit menyipit
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.39, h * 0.49),
          width: w * 0.068,
          height: w * 0.044,
        ),
        eyePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.61, h * 0.49),
          width: w * 0.068,
          height: w * 0.044,
        ),
        eyePaint,
      );
      return;
    }

    final radius = mood == 'wave' ? w * 0.036 : w * 0.032;
    final leftCenter = Offset(w * 0.39, h * 0.50);
    final rightCenter = Offset(w * 0.61, h * 0.50);
    canvas.drawCircle(leftCenter, radius, eyePaint);
    canvas.drawCircle(rightCenter, radius, eyePaint);

    // Titik highlight putih agar mata berbinar
    if (mood == 'wave' || mood == 'happy') {
      final sparkle = Paint()..color = AppColors.white;
      final sr = radius * 0.36;
      canvas.drawCircle(
        leftCenter + Offset(-radius * 0.3, -radius * 0.3),
        sr,
        sparkle,
      );
      canvas.drawCircle(
        rightCenter + Offset(-radius * 0.3, -radius * 0.3),
        sr,
        sparkle,
      );
    }
  }

  void _drawOpenSmile(Canvas canvas, double w, double h) {
    final mouthRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.58),
      width: w * 0.15,
      height: h * 0.14,
    );
    final mouthPath = Path()
      ..addArc(mouthRect, 0, math.pi)
      ..close();
    canvas.drawPath(mouthPath, Paint()..color = AppColors.ink);

    // Lidah pink kecil di bagian bawah mulut terbuka
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.63),
        width: w * 0.07,
        height: h * 0.045,
      ),
      Paint()..color = const Color(0xFFFF8BA7),
    );
  }

  void _drawAlternatingTears(Canvas canvas, double w, double h, double t) {
    void drawDrop(double x, double phaseShift) {
      final cycle = (t * 2.5 + phaseShift) % 1.0;
      final y = h * 0.56 + Curves.easeInQuad.transform(cycle) * h * 0.15;
      final alpha = 1.0 - Curves.easeInCubic.transform(cycle);
      canvas.drawCircle(
        Offset(x, y),
        w * 0.022,
        Paint()..color = AppColors.blue.withValues(alpha: alpha),
      );
    }

    drawDrop(w * 0.36, 0.0);
    drawDrop(w * 0.64, 0.5);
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

  void _drawMask(Canvas canvas, double w, double h, double t) {
    // Masker bergoyang halus saat "bernapas" (scale 1.0 - 1.03)
    final breath = 1.0 + 0.03 * (0.5 + 0.5 * math.sin(t * 6 * math.pi));
    canvas.save();
    canvas.translate(w * 0.50, h * 0.62);
    canvas.scale(breath);
    canvas.translate(-w * 0.50, -h * 0.62);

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
    canvas.restore();
  }

  void _drawSleepZ(Canvas canvas, double w, double h, double t) {
    void paintChar(
      String text,
      Offset baseOffset,
      double fontSize,
      double phaseShift,
    ) {
      final p = (t * 3.0 + phaseShift) % 1.0;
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
