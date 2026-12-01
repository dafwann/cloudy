import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/aqi_utils.dart';
import '../core/theme.dart';

/// Latar ilustrasi pemandangan dinamis yang digambar dengan CustomPainter.
class SceneBackground extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _ScenePainter(
          aqi: aqi,
          storm: storm,
          sky: sky,
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({
    required this.aqi,
    required this.storm,
    required this.sky,
  });

  final int aqi;
  final bool storm;
  final String sky;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Langit gradien vertikal
    final skyColors = _skyColors();
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: skyColors,
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // 2. Matahari (tidak ada saat badai)
    if (!storm) {
      final sunCenter = Offset(
        size.width * 0.82,
        math.min(78.0, size.height * 0.28),
      );
      final sunColor =
          aqi > 100 ? const Color(0xFFF2A65A) : const Color(0xFFFFD36A);
      canvas.drawCircle(
        sunCenter,
        42,
        Paint()..color = sunColor.withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        sunCenter,
        26,
        Paint()..color = sunColor,
      );
    }

    // 3. Awan latar (3 buah dengan ukuran berbeda)
    if (storm) {
      _drawCloud(
        canvas,
        Offset(size.width * 0.18, size.height * 0.22),
        1.0,
        const Color(0xFF46597A).withValues(alpha: 0.75),
      );
      _drawCloud(
        canvas,
        Offset(size.width * 0.50, size.height * 0.30),
        0.85,
        const Color(0xFF3B4D6B).withValues(alpha: 0.8),
      );
      _drawCloud(
        canvas,
        Offset(size.width * 0.80, size.height * 0.18),
        1.1,
        const Color(0xFF46597A).withValues(alpha: 0.7),
      );
    } else {
      _drawCloud(
        canvas,
        Offset(size.width * 0.16, size.height * 0.22),
        0.9,
        Colors.white.withValues(alpha: 0.7),
      );
      _drawCloud(
        canvas,
        Offset(size.width * 0.64, size.height * 0.14),
        0.75,
        Colors.white.withValues(alpha: 0.6),
      );
      _drawCloud(
        canvas,
        Offset(size.width * 0.90, size.height * 0.40),
        0.65,
        Colors.white.withValues(alpha: 0.65),
      );
    }

    // 4. Garis angin putih transparan saat udara baik (AQI <= 50)
    if (aqi <= 50 && !storm) {
      _drawWindLines(canvas, size);
    }

    // 5. Dua lapis gunung semi-transparan di bagian bawah
    _drawMountains(canvas, size);

    // 6. Siluet gedung + overlay kategori saat AQI > 100
    if (aqi > 100 && !storm) {
      _drawCitySilhouettes(canvas, size);
    }

    // 7. Bukit kurva di dasar area
    _drawHill(canvas, size);

    // 8. Pohon hanya saat AQI <= 100 dan bukan badai
    if (aqi <= 100 && !storm) {
      _drawTrees(canvas, size);
    }

    // 9. Garis hujan diagonal saat badai
    if (storm) {
      _drawRain(canvas, size);
    }

    // Overlay warna kategori tipis saat AQI > 100
    if (aqi > 100 && !storm) {
      final overlayColor = categoryOf(aqi).warna.withValues(alpha: 0.16);
      canvas.drawRect(rect, Paint()..color = overlayColor);
    }
  }

  List<Color> _skyColors() {
    if (storm) {
      return const [Color(0xFF5D7494), Color(0xFFA3B5CC)];
    }
    if (sky == 'splash') {
      return const [Color(0xFF8FD0FF), Color(0xFF2F86E6), Color(0xFF0B2F6B)];
    }
    if (aqi > 100) {
      return const [Color(0xFFE9EEF5), Color(0xFFF0CFA8)];
    }
    return const [AppColors.sky, AppColors.light];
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

  void _drawWindLines(Canvas canvas, Size size) {
    final windPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(size.width * 0.06, size.height * 0.44)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.40,
        size.width * 0.28,
        size.height * 0.44,
      )
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.46,
        size.width * 0.38,
        size.height * 0.43,
      );
    canvas.drawPath(path1, windPaint);

    final path2 = Path()
      ..moveTo(size.width * 0.60, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.52,
        size.width * 0.78,
        size.height * 0.56,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.58,
        size.width * 0.88,
        size.height * 0.55,
      );
    canvas.drawPath(path2, windPaint);
  }

  void _drawMountains(Canvas canvas, Size size) {
    final backMountain = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.18, size.height * 0.54)
      ..lineTo(size.width * 0.38, size.height * 0.70)
      ..lineTo(size.width * 0.58, size.height * 0.50)
      ..lineTo(size.width * 0.80, size.height * 0.68)
      ..lineTo(size.width, size.height * 0.56)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      backMountain,
      Paint()..color = const Color(0xFF5F9FE6).withValues(alpha: 0.55),
    );

    final frontMountain = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.82)
      ..lineTo(size.width * 0.26, size.height * 0.65)
      ..lineTo(size.width * 0.48, size.height * 0.80)
      ..lineTo(size.width * 0.72, size.height * 0.62)
      ..lineTo(size.width, size.height * 0.78)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      frontMountain,
      Paint()..color = const Color(0xFF2F78D6).withValues(alpha: 0.85),
    );
  }

  void _drawCitySilhouettes(Canvas canvas, Size size) {
    const heights = [0.22, 0.32, 0.26, 0.38, 0.24, 0.34, 0.40, 0.28, 0.30, 0.20];
    final paint = Paint()
      ..color = const Color(0xFF56708F).withValues(alpha: 0.42);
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
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  void _drawHill(Canvas canvas, Size size) {
    final hillColor = aqi <= 50
        ? const Color(0xFF5FC47A)
        : aqi <= 100
            ? const Color(0xFFA9C48A)
            : const Color(0xFF8D9AA8);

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

  void _drawRain(Canvas canvas, Size size) {
    final rainPaint = Paint()
      ..color = const Color(0xFFDCEBFF).withValues(alpha: 0.75)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    const cols = 7;
    const rows = 3;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final startX = size.width * (0.06 + c * 0.14 + (r % 2) * 0.05);
        final startY = size.height * (0.28 + r * 0.16 + (c % 2) * 0.04);
        canvas.drawLine(
          Offset(startX, startY),
          Offset(startX - 8, startY + 20),
          rainPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) {
    return oldDelegate.aqi != aqi ||
        oldDelegate.storm != storm ||
        oldDelegate.sky != sky;
  }
}
