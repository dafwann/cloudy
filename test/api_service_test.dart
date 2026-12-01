import 'package:cloudy/services/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ApiService fetchReport Makassar dan kota tidak ditemukan', () async {
    final api = ApiService();

    final report = await api.fetchReport('Makassar');
    debugPrint(
      'Makassar -> AQI: ${report.air.aqi} (${report.air.category.nama}), '
      'Dominan: ${report.air.dominantPollutant}, '
      'Suhu: ${report.weather?.temperature} C, '
      'Waktu: ${report.air.timeLabel}',
    );
    expect(report.place.name, isNotEmpty);
    expect(report.air.aqi, greaterThanOrEqualTo(0));
    expect(report.air.dominantPollutant, isNotEmpty);

    try {
      await api.fetchReport('asdfghjkl');
      fail('Seharusnya melempar Exception untuk kota tidak ditemukan');
    } catch (e) {
      final msg = friendly(e);
      debugPrint('asdfghjkl -> Error: $msg');
      expect(msg.toLowerCase(), contains('tidak ditemukan'));
    }
  });
}
