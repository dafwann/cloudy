/// Mengubah kode cuaca WMO dari Open-Meteo menjadi deskripsi bahasa Indonesia.
String weatherText(int? code) {
  if (code == null) return 'Tidak diketahui';
  if (code == 0) return 'Cerah';
  if (code == 1 || code == 2 || code == 3) return 'Berawan';
  if (code == 45 || code == 48) return 'Berkabut';
  if (code >= 51 && code <= 57) return 'Gerimis';
  if (code >= 61 && code <= 67) return 'Hujan';
  if (code >= 80 && code <= 82) return 'Hujan lebat';
  if (code >= 95 && code <= 99) return 'Badai petir';
  return 'Tidak diketahui';
}

/// Mengembalikan kunci ikon cuaca sederhana dari kode WMO Open-Meteo.
String weatherIconKey(int? code) {
  if (code == null) return 'unknown';
  if (code == 0) return 'clear';
  if (code == 1 || code == 2 || code == 3) return 'cloudy';
  if (code == 45 || code == 48) return 'fog';
  if (code >= 51 && code <= 57) return 'drizzle';
  if (code >= 61 && code <= 67) return 'rain';
  if (code >= 80 && code <= 82) return 'heavy_rain';
  if (code >= 95 && code <= 99) return 'thunderstorm';
  return 'unknown';
}
