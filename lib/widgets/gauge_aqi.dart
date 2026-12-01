import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Gauge setengah lingkaran untuk memvisualisasikan nilai US AQI (0–300+).
class GaugeAqi extends StatelessWidget {
  const GaugeAqi({
    super.key,
    required this.aqi,
    this.radius = 96,
  });

  final int aqi;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final target = aqi.clamp(0, 300).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, animatedAqi, _) {
        return SizedBox(
          width: radius * 2 + 28,
          height: radius + 42,
          child: Column(
            children: [
              SizedBox(
                width: radius * 2 + 28,
                height: radius + 16,
                child: CustomPaint(
                  painter: _GaugePainter(
                    value: animatedAqi,
                    radius: radius,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      '0',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                    Text(
                      '300+',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.value,
    required this.radius,
  });

  final double value;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, radius + 6);
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    // 5 segmen warna: 0-50, 50-100, 100-150, 150-200, 200-300
    const segments = [
      (50.0, AppColors.aqiGood),
      (50.0, AppColors.aqiModerate),
      (50.0, AppColors.aqiSensitive),
      (50.0, AppColors.aqiUnhealthy),
      (100.0, AppColors.aqiVeryUnhealthy),
    ];

    var startAngle = math.pi;
    for (final segment in segments) {
      final sweepAngle = (segment.$1 / 300.0) * math.pi;
      final paint = Paint()
        ..color = segment.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(arcRect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }

    // Jarum penunjuk nilai AQI
    final ratio = (value / 300.0).clamp(0.0, 1.0);
    final needleAngle = math.pi + ratio * math.pi;
    final needleLength = radius - 18;
    final tip = Offset(
      center.dx + needleLength * math.cos(needleAngle),
      center.dy + needleLength * math.sin(needleAngle),
    );

    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = AppColors.ink
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    // Hub lingkaran Ink dengan titik putih di tengah
    canvas.drawCircle(center, 7, Paint()..color = AppColors.ink);
    canvas.drawCircle(center, 2.8, Paint()..color = AppColors.white);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.radius != radius;
  }
}
