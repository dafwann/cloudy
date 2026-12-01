import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/aqi_utils.dart';
import '../core/theme.dart';
import '../core/weather_utils.dart';
import '../models/city_report.dart';
import '../models/forecast.dart';
import '../services/api_service.dart';
import '../widgets/aqi_pill.dart';
import '../widgets/mascot_awan.dart';
import '../widgets/scene_background.dart';
import '../widgets/sheet_container.dart';
import '../widgets/state_views.dart';

/// Layar rincian polutan, kondisi cuaca saat ini, dan prakiraan opsional.
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.report,
    this.apiService,
  });

  final CityReport report;
  final ApiService? apiService;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final Future<CityForecast> _forecastFuture;

  @override
  void initState() {
    super.initState();
    final api = widget.apiService ?? ApiService();
    _forecastFuture = api.fetchForecast(widget.report.place);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isCompact = media.size.height < 700;
    final sceneHeight = isCompact ? 226.0 : 250.0;
    final sheetTop = sceneHeight - 14.0;
    final topPad = math.max(28.0, media.padding.top + 8.0);

    final report = widget.report;
    final air = report.air;
    final cat = air.category;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SceneBackground(
              height: sceneHeight,
              aqi: air.aqi,
            ),
          ),

          // Top bar: tombol bulat kembali + nama kota & region di tengah
          Positioned(
            top: topPad,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Material(
                  color: AppColors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: AppColors.ink.withValues(alpha: 0.14),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.ink,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        report.place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      if (report.place.region != null &&
                          report.place.region!.isNotEmpty)
                        Text(
                          report.place.region!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.deep,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          // Hero tengah: angka AQI besar + pill kategori + maskot kanan
          Positioned(
            top: topPad + 46,
            left: 20,
            right: 20,
            height: (sheetTop - (topPad + 46) - 4).clamp(100.0, 140.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 68),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${air.aqi}',
                        style: TextStyle(
                          fontFamily: AppFonts.number,
                          fontSize: isCompact ? 56 : 68,
                          fontWeight: FontWeight.w700,
                          height: 0.96,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AqiPill(text: cat.nama, color: cat.warna),
                    ],
                  ),
                ),
                MascotAwan(
                  size: isCompact ? 64 : 74,
                  mood: air.aqi > 100 ? 'mask' : 'happy',
                ),
              ],
            ),
          ),

          // Sheet putih mulai dari y = 236
          Positioned.fill(
            top: sheetTop,
            child: SheetContainer(
              animate: true,
              expand: true,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Baris Polutan dominan
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text(
                              'Polutan dominan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            air.dominantPollutant,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 2. Judul + grid 3x2 polutan
                    const Text(
                      'Polutan (µg/m³)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPollutantGrid(report),
                    const SizedBox(height: 22),

                    // 3. Judul + grid 2x2 cuaca saat ini
                    const Text(
                      'Cuaca saat ini',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildWeatherSection(report),

                    // 4. Bagian opsional: prakiraan per jam & 5 hari
                    _buildOptionalForecast(),

                    const SizedBox(height: 22),
                    const Text(
                      'Data: Open-Meteo.com / CAMS ENSEMBLE data provider',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPollutantGrid(CityReport report) {
    final air = report.air;
    final items = [
      (label: 'PM2.5', value: air.pm25, subAqi: air.aqiPm25, decimals: 1),
      (label: 'PM10', value: air.pm10, subAqi: air.aqiPm10, decimals: 1),
      (label: 'O3 (Ozon)', value: air.ozone, subAqi: air.aqiOzone, decimals: 1),
      (label: 'NO2', value: air.no2, subAqi: air.aqiNo2, decimals: 1),
      (label: 'SO2', value: air.so2, subAqi: air.aqiSo2, decimals: 1),
      (label: 'CO', value: air.co, subAqi: air.aqiCo, decimals: 0),
    ];

    Widget buildRow(int start) {
      return Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _PollutantCard(
                name: items[start + i].label,
                valueText: items[start + i].value != null
                    ? items[start + i].value!.toStringAsFixed(items[start + i].decimals)
                    : '-',
                barColor: items[start + i].subAqi != null
                    ? categoryOf(items[start + i].subAqi!).warna
                    : AppColors.line,
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      children: [
        buildRow(0),
        const SizedBox(height: 10),
        buildRow(3),
      ],
    );
  }

  Widget _buildWeatherSection(CityReport report) {
    final weather = report.weather;
    if (weather == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: AppColors.muted),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Data cuaca tidak tersedia',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final temp = weather.temperature != null
        ? '${weather.temperature!.round()} °C'
        : '-';
    final feels = weather.apparentTemperature != null
        ? '${weather.apparentTemperature!.round()} °C'
        : '-';
    final humidity =
        weather.humidity != null ? '${weather.humidity!.round()}%' : '-';
    final wind =
        weather.windSpeed != null ? '${weather.windSpeed!.round()} km/h' : '-';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _WeatherCard(
                icon: Icons.thermostat_outlined,
                label: 'Suhu',
                value: temp,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _WeatherCard(
                icon: Icons.wb_sunny_outlined,
                label: 'Terasa seperti',
                value: feels,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _WeatherCard(
                icon: Icons.water_drop_outlined,
                label: 'Kelembapan',
                value: humidity,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _WeatherCard(
                icon: Icons.air,
                label: 'Angin',
                value: wind,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOptionalForecast() {
    return FutureBuilder<CityForecast>(
      future: _forecastFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonBlock(w: 120, h: 18, radius: 9),
                SizedBox(height: 12),
                SkeletonBlock(h: 112, radius: 18),
              ],
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final forecast = snapshot.data!;
        if (forecast.hourly.isEmpty && forecast.daily.isEmpty) {
          return const SizedBox.shrink();
        }

        final hourlyFive = forecast.hourly.take(5).toList();
        final hourlySeven = forecast.hourly.take(7).toList();

        // Hitung rentang suhu global untuk bar prakiraan 5 hari.
        var globalMin = double.infinity;
        var globalMax = double.negativeInfinity;
        for (final d in forecast.daily) {
          if (d.tempMin != null && d.tempMin! < globalMin) globalMin = d.tempMin!;
          if (d.tempMax != null && d.tempMax! > globalMax) globalMax = d.tempMax!;
        }
        if (!globalMin.isFinite || !globalMax.isFinite) {
          globalMin = 20;
          globalMax = 35;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hourlyFive.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                'Per jam (AQI)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Prakiraan indeks US AQI (lingkaran) & suhu (°C) 5 jam ke depan',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < hourlyFive.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _HourlyAqiCard(item: hourlyFive[i]),
                    ),
                  ],
                ],
              ),
            ],

            if (hourlySeven.length >= 2) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Suhu 7 Jam Ke Depan (°C)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Tren perubahan suhu udara per jam',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 112,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _TempCurvePainter(items: hourlySeven),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (forecast.daily.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text(
                '5 hari ke depan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Kondisi cuaca, peluang hujan (%), serta suhu min–maks (°C)',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              ...forecast.daily.map(
                (day) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _DailyRow(
                    day: day,
                    globalMin: globalMin,
                    globalMax: globalMax,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PollutantCard extends StatelessWidget {
  const _PollutantCard({
    required this.name,
    required this.valueText,
    required this.barColor,
  });

  final String name;
  final String valueText;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valueText,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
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

class _HourlyAqiCard extends StatelessWidget {
  const _HourlyAqiCard({required this.item});

  final HourlyForecast item;

  @override
  Widget build(BuildContext context) {
    final aqiVal = item.aqi;
    final circleColor =
        aqiVal != null ? categoryOf(aqiVal).warna : AppColors.muted;
    final tempText =
        item.temperature != null ? '${item.temperature!.round()}°' : '-';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            item.timeLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              aqiVal != null ? '$aqiVal' : '-',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tempText,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({
    required this.day,
    required this.globalMin,
    required this.globalMax,
  });

  final DailyForecast day;
  final double globalMin;
  final double globalMax;

  IconData _weatherIcon(int? code) {
    switch (weatherIconKey(code)) {
      case 'clear':
        return Icons.wb_sunny_rounded;
      case 'cloudy':
        return Icons.cloud_outlined;
      case 'fog':
        return Icons.blur_on_rounded;
      case 'drizzle':
      case 'rain':
      case 'heavy_rain':
        return Icons.water_drop_outlined;
      case 'thunderstorm':
        return Icons.thunderstorm_outlined;
      default:
        return Icons.cloud_queue_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final minVal = day.tempMin;
    final maxVal = day.tempMax;
    final span = math.max(1.0, globalMax - globalMin);
    final startFrac =
        minVal != null ? ((minVal - globalMin) / span).clamp(0.0, 1.0) : 0.0;
    final endFrac =
        maxVal != null ? ((maxVal - globalMin) / span).clamp(0.0, 1.0) : 1.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            child: Text(
              day.dayLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          Icon(
            _weatherIcon(day.weatherCode),
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              (day.rainProbability != null && day.rainProbability! > 0)
                  ? '${day.rainProbability}%'
                  : '',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.blue,
              ),
            ),
          ),
          SizedBox(
            width: 26,
            child: Text(
              minVal != null ? '${minVal.round()}' : '-',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final left = w * startFrac;
                final barW = math.max(12.0, w * (endFrac - startFrac));
                return Stack(
                  children: [
                    Container(
                      height: 6,
                      width: w,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Positioned(
                      left: left.clamp(0.0, math.max(0.0, w - barW)),
                      child: Container(
                        height: 6,
                        width: barW,
                        decoration: BoxDecoration(
                          color: AppColors.aqiSensitive,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 26,
            child: Text(
              maxVal != null ? '${maxVal.round()}' : '-',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TempCurvePainter extends CustomPainter {
  const _TempCurvePainter({required this.items});

  final List<HourlyForecast> items;

  @override
  void paint(Canvas canvas, Size size) {
    final temps = items.map((e) => e.temperature ?? 25.0).toList();
    final minT = temps.reduce(math.min);
    final maxT = temps.reduce(math.max);
    final span = math.max(1.0, maxT - minT);

    const padX = 16.0;
    const topY = 26.0;
    final bottomY = size.height - 26.0;
    final usableW = size.width - padX * 2;
    final usableH = bottomY - topY;

    final points = <Offset>[];
    for (var i = 0; i < items.length; i++) {
      final x = items.length == 1
          ? size.width / 2
          : padX + (i / (items.length - 1)) * usableW;
      final norm = (temps[i] - minT) / span;
      final y = bottomY - norm * usableH;
      points.add(Offset(x, y));
    }

    // Garis kurva suhu
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Titik, label suhu di atas, dan jam di bawah
    final dotPaint = Paint()..color = AppColors.primary;
    for (var i = 0; i < items.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 4, dotPaint);

      final tempText =
          items[i].temperature != null ? '${items[i].temperature!.round()}°' : '-';
      final tpTemp = TextPainter(
        text: TextSpan(
          text: tempText,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tpTemp.paint(canvas, Offset(p.dx - tpTemp.width / 2, p.dy - 18));

      final tpTime = TextPainter(
        text: TextSpan(
          text: items[i].timeLabel,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tpTime.paint(
        canvas,
        Offset(p.dx - tpTime.width / 2, size.height - 16),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TempCurvePainter oldDelegate) {
    return oldDelegate.items != items;
  }
}
