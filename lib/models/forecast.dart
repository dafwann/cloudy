/// Satu titik prakiraan per jam (AQI dan suhu).
class HourlyForecast {
  const HourlyForecast({
    required this.timeLabel,
    this.aqi,
    this.temperature,
    this.weatherCode,
  });

  final String timeLabel;
  final int? aqi;
  final double? temperature;
  final int? weatherCode;
}

/// Satu baris prakiraan harian (5 hari ke depan).
class DailyForecast {
  const DailyForecast({
    required this.dayLabel,
    this.weatherCode,
    this.rainProbability,
    this.tempMin,
    this.tempMax,
  });

  final String dayLabel;
  final int? weatherCode;
  final int? rainProbability;
  final double? tempMin;
  final double? tempMax;
}

/// Gabungan prakiraan per jam dan 5 hari ke depan dari Open-Meteo.
class CityForecast {
  const CityForecast({
    required this.hourly,
    required this.daily,
  });

  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  /// Membentuk [CityForecast] dari JSON Air Quality (hourly) dan Weather (hourly+daily).
  factory CityForecast.fromJson({
    required Map<String, dynamic> airJson,
    required Map<String, dynamic> weatherJson,
  }) {
    final airHourly = airJson['hourly'] as Map<String, dynamic>? ?? const {};
    final weatherHourly =
        weatherJson['hourly'] as Map<String, dynamic>? ?? const {};
    final weatherDaily =
        weatherJson['daily'] as Map<String, dynamic>? ?? const {};

    final wTimes = (weatherHourly['time'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final wTemps = weatherHourly['temperature_2m'] as List<dynamic>? ?? const [];
    final wCodes = weatherHourly['weather_code'] as List<dynamic>? ?? const [];

    final aTimes = (airHourly['time'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final aAqis = airHourly['us_aqi'] as List<dynamic>? ?? const [];

    // Peta waktu -> us_aqi agar sinkron dengan array jam cuaca.
    final aqiByTime = <String, int?>{};
    for (var i = 0; i < aTimes.length && i < aAqis.length; i++) {
      aqiByTime[aTimes[i]] = (aAqis[i] as num?)?.toInt();
    }

    // Cari index waktu terdekat dengan jam saat ini.
    final now = DateTime.now();
    var startIdx = 0;
    var bestDiff = const Duration(days: 365).inMinutes;
    for (var i = 0; i < wTimes.length; i++) {
      final dt = DateTime.tryParse(wTimes[i]);
      if (dt == null) continue;
      final diff = dt.difference(now).inMinutes.abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        startIdx = i;
      }
    }

    final hourlyList = <HourlyForecast>[];
    for (var offset = 0; offset < 7 && (startIdx + offset) < wTimes.length; offset++) {
      final idx = startIdx + offset;
      final rawTime = wTimes[idx];
      final dt = DateTime.tryParse(rawTime);
      final label = offset == 0
          ? 'Now'
          : (dt != null ? dt.hour.toString().padLeft(2, '0') : rawTime);
      final temp = idx < wTemps.length ? (wTemps[idx] as num?)?.toDouble() : null;
      final code = idx < wCodes.length ? (wCodes[idx] as num?)?.toInt() : null;

      hourlyList.add(
        HourlyForecast(
          timeLabel: label,
          aqi: aqiByTime[rawTime],
          temperature: temp,
          weatherCode: code,
        ),
      );
    }

    final dTimes = (weatherDaily['time'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final dCodes = weatherDaily['weather_code'] as List<dynamic>? ?? const [];
    final dMax =
        weatherDaily['temperature_2m_max'] as List<dynamic>? ?? const [];
    final dMin =
        weatherDaily['temperature_2m_min'] as List<dynamic>? ?? const [];
    final dRain = weatherDaily['precipitation_probability_max']
            as List<dynamic>? ??
        const [];

    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final dailyList = <DailyForecast>[];
    for (var i = 0; i < dTimes.length && i < 5; i++) {
      final dt = DateTime.tryParse(dTimes[i]);
      final dayLabel = i == 0
          ? 'Hari ini'
          : (dt != null ? dayNames[dt.weekday - 1] : dTimes[i]);
      dailyList.add(
        DailyForecast(
          dayLabel: dayLabel,
          weatherCode: i < dCodes.length ? (dCodes[i] as num?)?.toInt() : null,
          rainProbability:
              i < dRain.length ? (dRain[i] as num?)?.toInt() : null,
          tempMin: i < dMin.length ? (dMin[i] as num?)?.toDouble() : null,
          tempMax: i < dMax.length ? (dMax[i] as num?)?.toDouble() : null,
        ),
      );
    }

    return CityForecast(hourly: hourlyList, daily: dailyList);
  }
}
