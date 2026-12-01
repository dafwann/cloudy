import 'dart:async';

import 'package:cloudy/core/theme.dart';
import 'package:cloudy/models/air_quality.dart';
import 'package:cloudy/models/city_report.dart';
import 'package:cloudy/models/forecast.dart';
import 'package:cloudy/models/place.dart';
import 'package:cloudy/models/weather.dart';
import 'package:cloudy/screens/detail_screen.dart';
import 'package:cloudy/screens/home_screen.dart';
import 'package:cloudy/screens/tentang_screen.dart';
import 'package:cloudy/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApiService extends ApiService {
  _FakeApiService({required this.handler, this.forecastHandler});

  final Future<CityReport> Function(String city) handler;
  final Future<CityForecast> Function(Place place)? forecastHandler;

  @override
  Future<CityReport> fetchReport(String city) => handler(city);

  @override
  Future<CityForecast> fetchForecast(Place place) {
    if (forecastHandler != null) return forecastHandler!(place);
    return Future.error(Exception('Prakiraan tidak tersedia'));
  }
}

CityReport _sampleReport({required String name, required int aqi}) {
  return CityReport(
    place: Place(
      name: name,
      region: 'Sulawesi Tenggara, Indonesia',
      latitude: -3.99,
      longitude: 122.51,
    ),
    air: AirQuality(
      aqi: aqi,
      time: '2026-12-01T21:00',
      pm25: 12.4,
      pm10: 24.0,
    ),
    weather: const Weather(
      temperature: 26,
      apparentTemperature: 28,
      humidity: 80,
      windSpeed: 6,
      weatherCode: 1,
    ),
  );
}

Future<void> _pumpHomeAtSize(
  WidgetTester tester, {
  required Size size,
  required ApiService api,
  String? initialCity,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final notifier = ValueNotifier<String?>(null);
  addTearDown(notifier.dispose);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: HomeScreen(
          initialCity: initialCity,
          searchRequest: notifier,
          apiService: api,
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final size in [const Size(360, 640), const Size(412, 915)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('State Awal tanpa overflow pada $tag', (tester) async {
      await _pumpHomeAtSize(
        tester,
        size: size,
        api: _FakeApiService(handler: (_) async => _sampleReport(name: 'Kendari', aqi: 51)),
      );
      await tester.pump();
      expect(find.text('Cari kota untuk memulai'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('State Loading tanpa overflow pada $tag', (tester) async {
      final completer = Completer<CityReport>();
      await _pumpHomeAtSize(
        tester,
        size: size,
        initialCity: 'Kendari',
        api: _FakeApiService(handler: (_) => completer.future),
      );
      await tester.pump();
      expect(find.text('Mengambil data kualitas udara…'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('State Sukses AQI 51 tanpa overflow pada $tag', (tester) async {
      await _pumpHomeAtSize(
        tester,
        size: size,
        initialCity: 'Kendari',
        api: _FakeApiService(handler: (_) async => _sampleReport(name: 'Kota Kendari', aqi: 51)),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('51'), findsWidgets);
      expect(find.text('Sedang'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('State Sukses AQI 168 tanpa overflow pada $tag', (tester) async {
      await _pumpHomeAtSize(
        tester,
        size: size,
        initialCity: 'Jakarta',
        api: _FakeApiService(handler: (_) async => _sampleReport(name: 'Jakarta', aqi: 168)),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('168'), findsWidgets);
      expect(find.text('Tidak sehat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('State Error tanpa overflow pada $tag', (tester) async {
      await _pumpHomeAtSize(
        tester,
        size: size,
        initialCity: 'asdfghjkl',
        api: _FakeApiService(
          handler: (_) async => throw Exception('Kota "asdfghjkl" tidak ditemukan'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Kota "asdfghjkl" tidak ditemukan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('DetailScreen tanpa overflow pada $tag', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final api = _FakeApiService(
        handler: (_) async => _sampleReport(name: 'Makassar', aqi: 42),
        forecastHandler: (_) async => const CityForecast(
          hourly: [
            HourlyForecast(timeLabel: 'Now', aqi: 42, temperature: 31),
            HourlyForecast(timeLabel: '16', aqi: 46, temperature: 31),
            HourlyForecast(timeLabel: '17', aqi: 51, temperature: 30),
            HourlyForecast(timeLabel: '18', aqi: 55, temperature: 29),
            HourlyForecast(timeLabel: '19', aqi: 49, temperature: 28),
            HourlyForecast(timeLabel: '20', aqi: 45, temperature: 28),
            HourlyForecast(timeLabel: '21', aqi: 40, temperature: 27),
          ],
          daily: [
            DailyForecast(dayLabel: 'Hari ini', weatherCode: 1, rainProbability: 0, tempMin: 25, tempMax: 33),
            DailyForecast(dayLabel: 'Rab', weatherCode: 61, rainProbability: 65, tempMin: 25, tempMax: 32),
          ],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: DetailScreen(
            report: _sampleReport(name: 'Makassar', aqi: 42),
            apiService: api,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Polutan dominan'), findsOneWidget);
      expect(find.text('Per jam (AQI)'), findsOneWidget);
      expect(find.text('5 hari ke depan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('TentangScreen 4 sub-halaman tanpa overflow pada $tag', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: TentangScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('Apa itu AQI?'), findsOneWidget);
      expect(tester.takeException(), isNull);

      for (final chip in ['Kategori', 'Polutan', 'Aplikasi']) {
        await tester.tap(find.text(chip));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Air Quality App · v1.0'), findsOneWidget);
    });
  }
}
