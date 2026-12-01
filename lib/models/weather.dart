import '../core/weather_utils.dart';

/// Model data cuaca saat ini dari Open-Meteo Forecast API.
class Weather {
  const Weather({
    this.temperature,
    this.apparentTemperature,
    this.humidity,
    this.windSpeed,
    this.weatherCode,
  });

  final double? temperature;
  final double? apparentTemperature;
  final double? humidity;
  final double? windSpeed;
  final int? weatherCode;

  /// Membaca objek `current` dari respons JSON Forecast API.
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? const {};
    return Weather(
      temperature: (current['temperature_2m'] as num?)?.toDouble(),
      apparentTemperature:
          (current['apparent_temperature'] as num?)?.toDouble(),
      humidity: (current['relative_humidity_2m'] as num?)?.toDouble(),
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble(),
      weatherCode: (current['weather_code'] as num?)?.toInt(),
    );
  }

  /// Deskripsi kondisi cuaca dalam bahasa Indonesia.
  String get description => weatherText(weatherCode);
}
