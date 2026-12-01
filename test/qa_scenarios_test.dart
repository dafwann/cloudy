import 'package:cloudy/core/theme.dart';
import 'package:cloudy/models/air_quality.dart';
import 'package:cloudy/models/city_report.dart';
import 'package:cloudy/models/forecast.dart';
import 'package:cloudy/models/place.dart';
import 'package:cloudy/models/weather.dart';
import 'package:cloudy/screens/detail_screen.dart';
import 'package:cloudy/screens/home_screen.dart';
import 'package:cloudy/services/api_service.dart';
import 'package:cloudy/widgets/mascot_awan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _QaApiService extends ApiService {
  _QaApiService({required this.handler});

  final Future<CityReport> Function(String city) handler;

  @override
  Future<CityReport> fetchReport(String city) => handler(city);

  @override
  Future<CityForecast> fetchForecast(Place place) async =>
      const CityForecast(hourly: [], daily: []);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('QA (c): Error jaringan menampilkan pesan ramah dan ikon wifi_off',
      (tester) async {
    final notifier = ValueNotifier<String?>(null);
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeScreen(
            initialCity: 'Makassar',
            searchRequest: notifier,
            apiService: _QaApiService(
              handler: (_) async =>
                  throw Exception('Tidak ada koneksi internet'),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.text('Sambungkan ke internet lalu coba lagi.'), findsOneWidget);
  });

  testWidgets('QA (d): Kota terakhir dari SharedPreferences otomatis dimuat',
      (tester) async {
    SharedPreferences.setMockInitialValues({'last_city': 'Banjarmasin'});
    final notifier = ValueNotifier<String?>(null);
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeScreen(
            searchRequest: notifier,
            apiService: _QaApiService(
              handler: (city) async => CityReport(
                place: Place(
                  name: city,
                  region: 'Kalimantan Selatan, Indonesia',
                  latitude: -3.31,
                  longitude: 114.59,
                ),
                air: const AirQuality(aqi: 45, time: '2026-12-01T22:00'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Banjarmasin'), findsWidgets);
    expect(find.text('45'), findsOneWidget);
  });

  testWidgets('QA (f): Cuaca gagal (weather null) tetap tampil dengan "-"',
      (tester) async {
    final notifier = ValueNotifier<String?>(null);
    addTearDown(notifier.dispose);

    const report = CityReport(
      place: Place(
        name: 'Makassar',
        region: 'Sulawesi Selatan, Indonesia',
        latitude: -5.14,
        longitude: 119.43,
      ),
      air: AirQuality(aqi: 40, time: '2026-12-01T22:00', pm25: 9.2),
      weather: null,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeScreen(
            initialCity: 'Makassar',
            searchRequest: notifier,
            apiService: _QaApiService(handler: (_) async => report),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    // Suhu, Angin, Lembap tampil "-"
    expect(find.text('-'), findsNWidgets(3));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DetailScreen(
          report: report,
          apiService: _QaApiService(handler: (_) async => report),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Data cuaca tidak tersedia'), findsOneWidget);
  });

  testWidgets('QA (g) & (h): AQI > 100 maskot mask + back dari Detail menjaga hasil Home',
      (tester) async {
    final notifier = ValueNotifier<String?>(null);
    addTearDown(notifier.dispose);

    const jakartaReport = CityReport(
      place: Place(
        name: 'Jakarta',
        region: 'DKI Jakarta, Indonesia',
        latitude: -6.21,
        longitude: 106.84,
      ),
      air: AirQuality(aqi: 168, time: '2026-12-01T22:00', pm25: 88.6),
      weather: Weather(temperature: 31, humidity: 70, windSpeed: 9),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeScreen(
            initialCity: 'Jakarta',
            searchRequest: notifier,
            apiService: _QaApiService(handler: (_) async => jakartaReport),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final mascot = tester.widget<MascotAwan>(find.byType(MascotAwan));
    expect(mascot.mood, 'mask');

    await tester.ensureVisible(find.text('Lihat detail'));
    await tester.tap(find.text('Lihat detail'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Polutan dominan'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('168'), findsOneWidget);
    expect(find.text('Jakarta'), findsWidgets);
  });
}
