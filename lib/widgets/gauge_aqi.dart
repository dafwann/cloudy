import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/motion.dart';
import '../core/theme.dart';

/// Gauge setengah lingkaran untuk memvisualisasikan nilai US AQI (0–300+).
class GaugeAqi extends StatefulWidget {
  const GaugeAqi({
    super.key,
    required this.aqi,
    this.radius = 96,
  });

  final int aqi;
  final double radius;

  @override
  State<GaugeAqi> createState() => _GaugeAqiState();
}

class _GaugeAqiState extends State<GaugeAqi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late Animation<double> _needleAnim;
  late Animation<double> _sweepAnim;

  double _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.gauge,
    );

    final target = widget.aqi.clamp(0, 300).toDouble();
    _setupAnimations(from: 0, to: target);
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(covariant GaugeAqi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aqi != widget.aqi) {
      final from = _currentValue;
      final target = widget.aqi.clamp(0, 300).toDouble();
      _setupAnimations(from: from, to: target);
      _ctrl.forward(from: 0);
    }
  }

  void _setupAnimations({required double from, required double to}) {
    _needleAnim = Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(parent: _ctrl, curve: AppMotion.bounceCurve),
    );
    _sweepAnim = Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(parent: _ctrl, curve: AppMotion.enterCurve),
    );
    _ctrl.removeListener(_trackValue);
    _ctrl.addListener(_trackValue);
  }

  void _trackValue() {
    _currentValue = _needleAnim.value.clamp(0, 300);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_trackValue);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.radius * 2 + 28,
      height: widget.radius + 42,
      child: Column(
        children: [
          SizedBox(
            width: widget.radius * 2 + 28,
            height: widget.radius + 16,
            child: CustomPaint(
              painter: _GaugePainter(
                needleAnim: _needleAnim,
                sweepAnim: _sweepAnim,
                radius: widget.radius,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.needleAnim,
    required this.sweepAnim,
    required this.radius,
  }) : super(repaint: Listenable.merge([needleAnim, sweepAnim]));

  final Animation<double> needleAnim;
  final Animation<double> sweepAnim;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, radius + 6);
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    // Track latar belakang halus
    canvas.drawArc(
      arcRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = AppColors.soft
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt,
    );

    // 5 segmen warna tergambar bertahap hingga nilai sweepAnim
    const segments = [
      (0.0, 50.0, AppColors.aqiGood),
      (50.0, 100.0, AppColors.aqiModerate),
      (100.0, 150.0, AppColors.aqiSensitive),
      (150.0, 200.0, AppColors.aqiUnhealthy),
      (200.0, 300.0, AppColors.aqiVeryUnhealthy),
    ];

    final maxDrawn = sweepAnim.value.clamp(0.0, 300.0);
    for (final seg in segments) {
      if (maxDrawn <= seg.$1) break;
      final segEnd = math.min(maxDrawn, seg.$2);
      final startAngle = math.pi + (seg.$1 / 300.0) * math.pi;
      final sweepAngle = ((segEnd - seg.$1) / 300.0) * math.pi;
      if (sweepAngle <= 0) continue;

      canvas.drawArc(
        arcRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = seg.$3
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
    }

    // Jarum penunjuk dengan kurva easeOutBack
    final ratio = (needleAnim.value / 300.0).clamp(-0.04, 1.04);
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
    return oldDelegate.radius != radius;
  }
}
