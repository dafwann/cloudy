import '../core/aqi_utils.dart';

/// Model data kualitas udara saat ini dari Open-Meteo Air Quality API.
class AirQuality {
  const AirQuality({
    required this.aqi,
    required this.time,
    this.pm25,
    this.pm10,
    this.ozone,
    this.no2,
    this.so2,
    this.co,
    this.aqiPm25,
    this.aqiPm10,
    this.aqiOzone,
    this.aqiNo2,
    this.aqiSo2,
    this.aqiCo,
  });

  final int aqi;
  final String time;
  final double? pm25;
  final double? pm10;
  final double? ozone;
  final double? no2;
  final double? so2;
  final double? co;
  final int? aqiPm25;
  final int? aqiPm10;
  final int? aqiOzone;
  final int? aqiNo2;
  final int? aqiSo2;
  final int? aqiCo;

  /// Membaca objek `current` dari respons JSON Air Quality API.
  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>?;
    if (current == null) {
      throw Exception('Data kualitas udara belum tersedia untuk lokasi ini');
    }

    final rawAqi = (current['us_aqi'] as num?)?.toInt();
    if (rawAqi == null) {
      throw Exception('Data kualitas udara belum tersedia untuk lokasi ini');
    }

    return AirQuality(
      aqi: rawAqi,
      time: (current['time'] as String?) ?? '',
      pm25: (current['pm2_5'] as num?)?.toDouble(),
      pm10: (current['pm10'] as num?)?.toDouble(),
      ozone: (current['ozone'] as num?)?.toDouble(),
      no2: (current['nitrogen_dioxide'] as num?)?.toDouble(),
      so2: (current['sulphur_dioxide'] as num?)?.toDouble(),
      co: (current['carbon_monoxide'] as num?)?.toDouble(),
      aqiPm25: (current['us_aqi_pm2_5'] as num?)?.toInt(),
      aqiPm10: (current['us_aqi_pm10'] as num?)?.toInt(),
      aqiOzone: (current['us_aqi_ozone'] as num?)?.toInt(),
      aqiNo2: (current['us_aqi_nitrogen_dioxide'] as num?)?.toInt(),
      aqiSo2: (current['us_aqi_sulphur_dioxide'] as num?)?.toInt(),
      aqiCo: (current['us_aqi_carbon_monoxide'] as num?)?.toInt(),
    );
  }

  /// Polutan dengan sub-indeks US AQI tertinggi.
  String get dominantPollutant {
    return dominantName({
      'PM2.5': aqiPm25?.toDouble(),
      'PM10': aqiPm10?.toDouble(),
      'O3': aqiOzone?.toDouble(),
      'NO2': aqiNo2?.toDouble(),
      'SO2': aqiSo2?.toDouble(),
      'CO': aqiCo?.toDouble(),
    });
  }

  /// Kategori US AQI untuk nilai [aqi].
  AqiCategory get category => categoryOf(aqi);

  /// Memformat waktu ISO (mis. `2026-11-29T15:00`) menjadi `29 Nov 2026, 15:00`.
  String get timeLabel {
    final dt = DateTime.tryParse(time);
    if (dt == null) return time;

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final month = months[dt.month - 1];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} $month ${dt.year}, $hour:$minute';
  }
}
