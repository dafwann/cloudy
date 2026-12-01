import 'air_quality.dart';
import 'place.dart';
import 'weather.dart';

/// Gabungan laporan lokasi, kualitas udara, dan cuaca (opsional).
class CityReport {
  const CityReport({
    required this.place,
    required this.air,
    this.weather,
  });

  final Place place;
  final AirQuality air;
  final Weather? weather;
}
