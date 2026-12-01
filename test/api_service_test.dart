import 'package:cloudy/services/api_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('QA (a) & (b): fetchReport Jakarta, Makassar, Banjarmasin, dan asdfghjkl', () async {
    final api = ApiService();

    for (final city in ['Jakarta', 'Makassar', 'Banjarmasin']) {
      final report = await api.fetchReport(city);
      debugPrint(
        '$city -> ${report.place.name}, AQI: ${report.air.aqi} '
        '(${report.air.category.nama}), Dominan: ${report.air.dominantPollutant}, '
        'Suhu: ${report.weather?.temperature} C',
      );
      expect(report.place.name, isNotEmpty);
      expect(report.air.aqi, greaterThanOrEqualTo(0));
    }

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
