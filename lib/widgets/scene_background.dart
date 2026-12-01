import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/aqi_utils.dart';
import '../core/motion.dart';
import '../core/theme.dart';

/// Latar ilustrasi pemandangan dinamis dengan animasi ambient dan transisi warna halus.
class SceneBackground extends StatefulWidget {
  const SceneBackground({
    super.key,
    this.height = 340,
    this.aqi = 30,
    this.storm = false,
    this.sky = 'normal',
  });

  final double height;
  final int aqi;
  final bool storm;
  final String sky;

  @override
  State<SceneBackground> createState() => _SceneBackgroundState();
}

class _SceneBackgroundState extends State<SceneBackground>
    with TickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  late final AnimationController _colorCtrl;
  late final Animation<double> _colorCurve;

  late _ScenePalette _fromPalette;
  late _ScenePalette _toPalette;

  @override
  void initState() {
    super.initState();
    // Satu controller untuk seluruh gerak ambient (awan, halo, angin, hujan).
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 48),
    )..repeat();

    _colorCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.slow,
      value: 1.0,
    );
    _colorCurve = CurvedAnimation(
      parent: _colorCtrl,
      curve: AppMotion.enterCurve,
    );

    _fromPalette = _ScenePalette.resolve(
      aqi: widget.aqi,
      storm: widget.storm,
      sky: widget.sky,
    );
    _toPalette = _fromPalette;
  }

  @override
  void didUpdateWidget(covariant SceneBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aqi != widget.aqi ||
        oldWidget.storm != widget.storm ||
        oldWidget.sky != widget.sky) {
      _fromPalette = _ScenePalette.lerp(
        _fromPalette,
        _toPalette,
        _colorCurve.value,
      );
      _toPalette = _ScenePalette.resolve(
        aqi: widget.aqi,
        storm: widget.storm,
        sky: widget.sky,
      );
      _colorCtrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _colorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: CustomPaint(
          painter: _ScenePainter(
            ambient: _ambientCtrl,
            colorProgress: _colorCurve,
            fromPalette: _fromPalette,
            toPalette: _toPalette,
            aqi: widget.aqi,
            storm: widget.storm,
          ),
        ),
      ),
    );
  }
}

class _ScenePalette {
  const _ScenePalette({
    required this.skyTop,
    required this.skyMid,
    required this.skyBottom,
    required this.sunColor,
    required this.hillColor,
    required this.overlayColor,
  });

  final Color skyTop;
  final Color skyMid;
  final Color skyBottom;
  final Color sunColor;
  final Color hillColor;
  final Color overlayColor;

  factory _ScenePalette.resolve({
    required int aqi,
    required bool storm,
    required String sky,
  }) {
    late final Color top;
    late final Color mid;
    late final Color bottom;

    if (storm) {
      top = const Color(0xFF5D7494);
      mid = const Color(0xFF8095B0);
      bottom = const Color(0xFFA3B5CC);
    } else if (sky == 'splash') {
      top = const Color(0xFF8FD0FF);
      mid = const Color(0xFF2F86E6);
      bottom = const Color(0xFF0B2F6B);
    } else if (aqi > 100) {
      top = const Color(0xFFE9EEF5);
      mid = const Color(0xFFECE0D0);
      bottom = const Color(0xFFF0CFA8);
    } else {
      top = AppColors.sky;
      mid = const Color(0xFFC8E4FD);
      bottom = AppColors.light;
    }

    final sun =
        aqi > 100 ? const Color(0xFFF2A65A) : const Color(0xFFFFD36A);
    final hill = aqi <= 50
        ? const Color(0xFF5FC47A)
        : aqi <= 100
            ? const Color(0xFFA9C48A)
            : const Color(0xFF8D9AA8);
    final overlay = (aqi > 100 && !storm)
        ? categoryOf(aqi).warna.withValues(alpha: 0.16)
        : Colors.transparent;

    return _ScenePalette(
      skyTop: top,
      skyMid: mid,
      skyBottom: bottom,
      sunColor: sun,
      hillColor: hill,
      overlayColor: overlay,
    );
  }

  static _ScenePalette lerp(_ScenePalette a, _ScenePalette b, double t) {
    return _ScenePalette(
      skyTop: Color.lerp(a.skyTop, b.skyTop, t) ?? b.skyTop,
      skyMid: Color.lerp(a.skyMid, b.skyMid, t) ?? b.skyMid,
      skyBottom: Color.lerp(a.skyBottom, b.skyBottom, t) ?? b.skyBottom,
      sunColor: Color.lerp(a.sunColor, b.sunColor, t) ?? b.sunColor,
      hillColor: Color.lerp(a.hillColor, b.hillColor, t) ?? b.hillColor,
      overlayColor: Color.lerp(a.overlayColor, b.overlayColor, t) ?? b.overlayColor,
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.ambient,
    required this.colorProgress,
    required this.fromPalette,
    required this.toPalette,
    required this.aqi,
    required this.storm,
  }) : super(repaint: Listenable.merge([ambient, colorProgress]));

  final Animation<double> ambient;
  final Animation<double> colorProgress;
  final _ScenePalette fromPalette;
  final _ScenePalette toPalette;
  final int aqi;
  final bool storm;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final palette = _ScenePalette.lerp(
      fromPalette,
      toPalette,
      colorProgress.value,
    );
    final t = ambient.value;

    // 1. Langit gradien vertikal dengan transisi halus
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.skyTop, palette.skyMid, palette.skyBottom],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // 2. Matahari + halo berdenyut lembut (tidak ada saat badai)
    if (!storm) {
      final sunCenter = Offset(
        size.width * 0.82,
        math.min(78.0, size.height * 0.28),
      );
      final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi * 12);
      final haloRadius = 40.0 + pulse * 6.0;
      canvas.drawCircle(
        sunCenter,
        haloRadius,
        Paint()
          ..color = palette.sunColor.withValues(alpha: 0.22 + pulse * 0.10),
      );
      canvas.drawCircle(
        sunCenter,
        26,
        Paint()..color = palette.sunColor,
      );
    }

    // 3. Awan bergeser perlahan ke kanan dengan kecepatan berbeda (efek kedalaman)
    double driftX(double baseFrac, double speed) {
      final span = size.width + 140;
      return ((baseFrac * span + t * span * speed) % span) - 70;
    }

    if (storm) {
      _drawCloud(
        canvas,
        Offset(driftX(0.18, 1.0), size.height * 0.22),
        1.0,
        const Color(0xFF46597A).withValues(alpha: 0.75),
      );
      _drawCloud(
        canvas,
        Offset(driftX(0.50, 1.3), size.height * 0.30),
        0.85,
        const Color(0xFF3B4D6B).withValues(alpha: 0.8),
      );
      _drawCloud(
        canvas,
        Offset(driftX(0.80, 0.85), size.height * 0.18),
        1.1,
        const Color(0xFF46597A).withValues(alpha: 0.7),
      );
    } else {
      _drawCloud(
        canvas,
        Offset(driftX(0.16, 1.0), size.height * 0.22),
        0.9,
        Colors.white.withValues(alpha: 0.7),
      );
      _drawCloud(
        canvas,
        Offset(driftX(0.64, 1.25), size.height * 0.14),
        0.75,
        Colors.white.withValues(alpha: 0.6),
      );
      _drawCloud(
        canvas,
        Offset(driftX(0.90, 0.8), size.height * 0.40),
        0.65,
        Colors.white.withValues(alpha: 0.65),
      );
    }

    // 4. Garis angin mengalir lembut saat udara baik (AQI <= 50)
    if (aqi <= 50 && !storm) {
      _drawWindLines(canvas, size, t);
    }

    // 5. Dua lapis gunung semi-transparan di bagian bawah
    _drawMountains(canvas, size);

    // 6. Siluet gedung saat AQI > 100
    if (aqi > 100 && !storm) {
      _drawCitySilhouettes(canvas, size);
    }

    // 7. Bukit kurva dengan warna yang bertransisi halus
    _drawHill(canvas, size, palette.hillColor);

    // 8. Pohon hanya saat AQI <= 100 dan bukan badai
    if (aqi <= 100 && !storm) {
      _drawTrees(canvas, size);
    }

    // 9. Garis hujan diagonal jatuh terus-menerus saat badai
    if (storm) {
      _drawRain(canvas, size, t);
    }

    // Overlay warna kategori tipis
    if (palette.overlayColor.a > 0) {
      canvas.drawRect(rect, Paint()..color = palette.overlayColor);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Color color) {
    final paint = Paint()..color = color;
    final w = 64 * scale;
    final h = 22 * scale;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: w, height: h),
        Radius.circular(11 * scale),
      ),
      paint,
    );
    canvas.drawCircle(
      center + Offset(-12 * scale, -8 * scale),
      13 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(2 * scale, -13 * scale),
      16 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(15 * scale, -7 * scale),
      11 * scale,
      paint,
    );
  }

  void _drawWindLines(Canvas canvas, Size size, double t) {
    final phase = t * 2 * math.pi * 10;
    final sway1 = math.sin(phase) * 5;
    final sway2 = math.cos(phase) * 4;
    final alpha1 = 0.45 + 0.25 * (0.5 + 0.5 * math.sin(phase));
    final alpha2 = 0.45 + 0.25 * (0.5 + 0.5 * math.cos(phase));

    final paint1 = Paint()
      ..color = Colors.white.withValues(alpha: alpha1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(size.width * 0.06 + sway1, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.18 + sway1,
        size.height * 0.40,
        size.width * 0.28 + sway1,
        size.height * 0.44,
      )
      ..quadraticBezierTo(
        size.width * 0.34 + sway1,
        size.height * 0.46,
        size.width * 0.38 + sway1,
        size.height * 0.43,
      );
    canvas.drawPath(path1, paint1);

    final paint2 = Paint()
      ..color = Colors.white.withValues(alpha: alpha2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final path2 = Path()
      ..moveTo(size.width * 0.60 + sway2, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.70 + sway2,
        size.height * 0.52,
        size.width * 0.78 + sway2,
        size.height * 0.56,
      )
      ..quadraticBezierTo(
        size.width * 0.84 + sway2,
        size.height * 0.58,
        size.width * 0.88 + sway2,
        size.height * 0.55,
      );
    canvas.drawPath(path2, paint2);
  }

  void _drawMountains(Canvas canvas, Size size) {
    // Gunung belakang dengan punggung melengkung halus (lebih rendah agar teks hero kontras)
    final backMountain = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.16,
        size.height * 0.58,
        size.width * 0.30,
        size.height * 0.72,
      )
      ..quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.78,
        size.width * 0.54,
        size.height * 0.60,
      )
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.50,
        size.width * 0.80,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.74,
        size.width,
        size.height * 0.64,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      backMountain,
      Paint()..color = const Color(0xFF5F9FE6).withValues(alpha: 0.48),
    );

    // Gunung depan dengan puncak membulat lembut
    final frontMountain = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.85)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.68,
        size.width * 0.40,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.85,
        size.width * 0.68,
        size.height * 0.68,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.62,
        size.width,
        size.height * 0.80,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      frontMountain,
      Paint()..color = const Color(0xFF2F78D6).withValues(alpha: 0.72),
    );
  }

  void _drawCitySilhouettes(Canvas canvas, Size size) {
    const heights = [0.22, 0.32, 0.26, 0.38, 0.24, 0.34, 0.40, 0.28, 0.30, 0.20];
    final paint = Paint()
      ..color = const Color(0xFF56708F).withValues(alpha: 0.40);
    final count = heights.length;
    final slotWidth = size.width / count;

    for (var i = 0; i < count; i++) {
      final bh = size.height * heights[i];
      final bw = slotWidth * 0.72;
      final left = i * slotWidth + (slotWidth - bw) / 2;
      final top = size.height - bh - size.height * 0.04;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, bw, bh + size.height * 0.04),
          topLeft: const Radius.circular(7),
          topRight: const Radius.circular(7),
        ),
        paint,
      );
    }
  }

  void _drawHill(Canvas canvas, Size size, Color hillColor) {
    final hill = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.78,
        size.width * 0.56,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.96,
        size.width,
        size.height * 0.85,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(hill, Paint()..color = hillColor);
  }

  void _drawTrees(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.10, size.height * 0.85),
      Offset(size.width * 0.23, size.height * 0.87),
      Offset(size.width * 0.76, size.height * 0.88),
      Offset(size.width * 0.88, size.height * 0.85),
    ];
    final scales = [1.0, 0.8, 0.75, 1.05];

    for (var i = 0; i < positions.length; i++) {
      _drawTree(canvas, positions[i], scales[i]);
    }
  }

  void _drawTree(Canvas canvas, Offset base, double scale) {
    final trunkPaint = Paint()..color = const Color(0xFF6B4F35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: base + Offset(0, 6 * scale),
          width: 4 * scale,
          height: 14 * scale,
        ),
        const Radius.circular(2),
      ),
      trunkPaint,
    );

    final leafDark = Paint()..color = const Color(0xFF42A55B);
    final leafLight = Paint()..color = const Color(0xFF5CC875);
    canvas.drawCircle(base + Offset(-6 * scale, -2 * scale), 8 * scale, leafDark);
    canvas.drawCircle(base + Offset(6 * scale, -2 * scale), 8 * scale, leafDark);
    canvas.drawCircle(base + Offset(0, -9 * scale), 10 * scale, leafLight);
  }

  void _drawRain(Canvas canvas, Size size, double t) {
    final rainPaint = Paint()
      ..color = const Color(0xFFDCEBFF).withValues(alpha: 0.75)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final fall = (t * 40) % 1.0;
    const cols = 7;
    const rows = 4;
    final areaHeight = size.height * 0.65;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final baseY = ((r / rows) + fall) % 1.0;
        final startY = size.height * 0.14 + baseY * areaHeight;
        final startX = size.width * (0.08 + c * 0.14 + (r % 2) * 0.04) -
            baseY * 18;
        canvas.drawLine(
          Offset(startX, startY),
          Offset(startX - 7, startY + 18),
          rainPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) {
    return oldDelegate.aqi != aqi ||
        oldDelegate.storm != storm ||
        oldDelegate.toPalette != toPalette;
  }
}
