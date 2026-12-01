import 'package:cloudy/models/history_item.dart';
import 'package:cloudy/services/local_storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalStorageService menyimpan dan membaca last_city', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalStorageService();

    expect(await storage.getLastCity(), isNull);

    await storage.saveLastCity('Makassar');
    final saved = await storage.getLastCity();
    debugPrint('last_city tersimpan: $saved');
    expect(saved, 'Makassar');
  });

  test('HistoryItem toMap, fromMap, dan formatWaktu', () {
    final waktu = HistoryItem.formatWaktu(DateTime(2026, 11, 29, 15, 2));
    debugPrint('Format waktu: $waktu');
    expect(waktu, '29 Nov 2026, 15:02');

    final item = HistoryItem(
      id: 1,
      kota: 'Makassar',
      aqi: 42,
      waktu: waktu,
    );
    final map = item.toMap();
    final restored = HistoryItem.fromMap(map);
    expect(restored.id, 1);
    expect(restored.kota, 'Makassar');
    expect(restored.aqi, 42);
    expect(restored.waktu, '29 Nov 2026, 15:02');
  });
}
