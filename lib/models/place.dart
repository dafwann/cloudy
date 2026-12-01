/// Model lokasi hasil pencarian geocoding Open-Meteo.
class Place {
  const Place({
    required this.name,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String? region;
  final double latitude;
  final double longitude;

  /// Membentuk objek [Place] dari satu elemen `results` pada respons geocoding.
  factory Place.fromJson(Map<String, dynamic> json) {
    final admin1 = (json['admin1'] as String?)?.trim();
    final country = (json['country'] as String?)?.trim();

    final regionParts = [
      if (admin1 != null && admin1.isNotEmpty) admin1,
      if (country != null && country.isNotEmpty) country,
    ];

    return Place(
      name: (json['name'] as String?)?.trim() ?? '',
      region: regionParts.isEmpty ? null : regionParts.join(', '),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
