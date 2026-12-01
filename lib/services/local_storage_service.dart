import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penyimpanan lokal sederhana menggunakan SharedPreferences.
class LocalStorageService {
  static const String _lastCityKey = 'last_city';

  /// Menyimpan nama kota terakhir yang berhasil dicari.
  Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCityKey, city.trim());
  }

  /// Membaca nama kota terakhir yang tersimpan, atau null jika belum ada.
  Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_lastCityKey);
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value;
  }
}
