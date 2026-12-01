import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/air_quality.dart';
import '../models/city_report.dart';
import '../models/forecast.dart';
import '../models/place.dart';
import '../models/weather.dart';

/// Mengubah objek error menjadi pesan ramah pengguna tanpa awalan "Exception: ".
String friendly(Object e) {
  final raw = e.toString();
  const prefix = 'Exception: ';
  if (raw.startsWith(prefix)) {
    return raw.substring(prefix.length);
  }
  return raw;
}

/// Layanan pengambilan data lokasi, kualitas udara, dan cuaca dari Open-Meteo.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 10);

  /// Mengambil laporan lengkap (lokasi, AQI, dan cuaca) berdasarkan nama [city].
  Future<CityReport> fetchReport(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) {
      throw Exception('Masukkan nama kota terlebih dahulu');
    }

    final place = await _geocode(trimmed);

    // Ambil AQI dan cuaca secara paralel; kegagalan cuaca tidak menggagalkan laporan.
    final airFuture = _fetchAir(place);
    final weatherFuture = _fetchWeather(place)
        .then<Weather?>((weather) => weather)
        .catchError((_) => null);

    final results = await Future.wait([airFuture, weatherFuture]);
    final air = results[0] as AirQuality;
    final weather = results[1] as Weather?;

    return CityReport(place: place, air: air, weather: weather);
  }

  /// Mengambil prakiraan AQI per jam dan cuaca 5 hari untuk [place].
  Future<CityForecast> fetchForecast(Place place) async {
    final airUri = Uri.https(
      'air-quality-api.open-meteo.com',
      '/v1/air-quality',
      {
        'latitude': place.latitude.toString(),
        'longitude': place.longitude.toString(),
        'timezone': 'auto',
        'hourly': 'us_aqi',
        'forecast_days': '1',
      },
    );

    final weatherUri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': place.latitude.toString(),
        'longitude': place.longitude.toString(),
        'timezone': 'auto',
        'hourly': 'temperature_2m,weather_code',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'forecast_days': '5',
      },
    );

    final results = await Future.wait([_getJson(airUri), _getJson(weatherUri)]);
    return CityForecast.fromJson(
      airJson: results[0],
      weatherJson: results[1],
    );
  }

  Future<Place> _geocode(String city) async {
    final uri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': city,
        'count': '1',
        'language': 'id',
      },
    );

    final data = await _getJson(uri);
    final results = data['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw Exception('Kota "$city" tidak ditemukan');
    }

    return Place.fromJson(results.first as Map<String, dynamic>);
  }

  Future<AirQuality> _fetchAir(Place place) async {
    final uri = Uri.https(
      'air-quality-api.open-meteo.com',
      '/v1/air-quality',
      {
        'latitude': place.latitude.toString(),
        'longitude': place.longitude.toString(),
        'timezone': 'auto',
        'current':
            'us_aqi,pm2_5,pm10,ozone,nitrogen_dioxide,sulphur_dioxide,carbon_monoxide,'
            'us_aqi_pm2_5,us_aqi_pm10,us_aqi_ozone,us_aqi_nitrogen_dioxide,'
            'us_aqi_sulphur_dioxide,us_aqi_carbon_monoxide',
      },
    );

    final data = await _getJson(uri);
    return AirQuality.fromJson(data);
  }

  Future<Weather> _fetchWeather(Place place) async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': place.latitude.toString(),
        'longitude': place.longitude.toString(),
        'timezone': 'auto',
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,'
            'wind_speed_10m,weather_code',
      },
    );

    final data = await _getJson(uri);
    return Weather.fromJson(data);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat data (kode ${response.statusCode})');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw Exception('Koneksi lambat, coba lagi');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet');
    } on FormatException {
      throw Exception('Format data dari server tidak valid');
    }
  }
}
