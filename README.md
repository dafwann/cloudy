# Cloudy 🌥️ · Air Quality App

Aplikasi Android berbasis Flutter untuk memantau indeks kualitas udara (**US AQI**), rincian polutan, kondisi cuaca terkini, serta prakiraan per jam dan 5 hari ke depan. Seluruh ilustrasi pemandangan dan maskot **Awan** digambar langsung menggunakan `CustomPainter` tanpa aset gambar eksternal.

## Fitur Utama
- **Pencarian Kota Real-Time**: mencari kualitas udara dan cuaca di kota mana saja melalui Open-Meteo API (tanpa API key).
- **Visualisasi Dinamis**: latar pemandangan, warna kategori US AQI (6 tingkat), meteran gauge animasi, serta ekspresi maskot Awan (`wave`, `happy`, `mask`, `sad`, `sleep`) berubah mengikuti kondisi udara dan state aplikasi.
- **Detail Polutan & Prakiraan**: rincian 6 polutan (`PM2.5`, `PM10`, `O3`, `NO2`, `SO2`, `CO`) lengkap dengan sub-indeks AQI, cuaca saat ini, prakiraan AQI per jam, grafik suhu 7 jam, dan prakiraan cuaca 5 hari ke depan.
- **Riwayat Pencarian (SQLite)**: menyimpan hingga 20 pencarian terakhir tanpa duplikat, mendukung tap untuk mencari ulang, hapus satuan (ikon/geser), dan hapus semua.
- **Edukasi AQI (Tentang)**: penjelasan apa itu AQI, skala 6 kategori & warna, informasi polutan, dan profil aplikasi.

## Pemenuhan Kriteria Tugas
1. **REST API (`http` + JSON parsing)**:
   - Diimplementasikan di `lib/services/api_service.dart` (`ApiService.fetchReport` dan `ApiService.fetchForecast`) menggunakan `package:http` dan `Uri.https`.
   - Respons JSON di-parse ke model null-safe melalui `factory ...fromJson` (`Place`, `AirQuality`, `Weather`, `CityForecast`).
   - Penanganan error ramah berbahasa Indonesia untuk timeout 10 detik, tidak ada internet (`SocketException`), status non-200, dan kota tidak ditemukan.
2. **Asynchronous UI (`FutureBuilder`)**:
   - `lib/screens/home_screen.dart` memisahkan proses fetch ke method `_search()` (bukan di dalam `build`/`builder`) dan memakai `FutureBuilder<CityReport>` untuk merender state **Awal**, **Loading** (`ConnectionState.waiting` + skeleton shimmer), **Success**, dan **Error** (`hasError` + tombol *Coba lagi*).
   - `FutureBuilder` juga dipakai di `DetailScreen` (prakiraan opsional) dan `RiwayatScreen` (query SQLite).
3. **Local Storage (`SharedPreferences` + `SQLite`)**:
   - **SharedPreferences** (`lib/services/local_storage_service.dart`): menyimpan dan memuat otomatis `last_city` saat aplikasi dibuka.
   - **SQLite** (`lib/services/history_database.dart`): singleton `HistoryDatabase` dengan database `riwayat.db`, tabel `riwayat`, method `insertOrReplace`, `getAll`, `delete`, dan `clearAll`.

## Endpoint Open-Meteo (Tanpa API Key)
1. **Geocoding**: `https://geocoding-api.open-meteo.com/v1/search` (`name`, `count=1`, `language=id`)
2. **Air Quality**: `https://air-quality-api.open-meteo.com/v1/air-quality` (`latitude`, `longitude`, `timezone=auto`, `current=...`, `hourly=us_aqi`)
3. **Weather Forecast**: `https://api.open-meteo.com/v1/forecast` (`latitude`, `longitude`, `timezone=auto`, `current=...`, `hourly=...`, `daily=...`)

## Struktur Folder
```text
assets/
  fonts/               # Font lokal Plus Jakarta Sans, Poppins, Barlow Condensed
lib/
  main.dart            # Entry point aplikasi
  app_shell.dart       # Kerangka navigasi 3 tab + AppBottomNav
  core/                # theme.dart, aqi_utils.dart, weather_utils.dart, motion.dart
  models/              # place, air_quality, weather, forecast, history_item, city_report
  services/            # api_service, local_storage_service, history_database
  widgets/             # scene_background, mascot_awan, gauge_aqi, bottom_nav, dll.
  screens/             # splash_screen, home_screen, detail_screen, riwayat_screen, tentang_screen
test/                  # Unit test & widget test responsif (360x640 & 412x915)
```

## Alur Aplikasi
1. `SplashScreen` tampil 2 detik sambil membaca `last_city` dari `SharedPreferences`, lalu masuk ke `AppShell`.
2. `HomeScreen` otomatis mencari `last_city` jika ada, atau menampilkan state awal (*"Cari kota untuk memulai"*).
3. Saat pencarian berhasil, `last_city` disimpan ke `SharedPreferences` dan kota dicatat ke SQLite (`insertOrReplace`).
4. Pengguna dapat menekan **"Lihat detail"** untuk membuka `DetailScreen`, berpindah ke tab **Riwayat** untuk melihat/memilih ulang pencarian lama, atau membuka tab **Tentang** untuk edukasi AQI.

## Cara Menjalankan
```bash
flutter pub get
flutter run
```
Untuk menjalankan pengujian dan analisis statis:
```bash
flutter analyze
flutter test
```
Untuk membuat APK rilis Android:
```bash
flutter build apk --release
```

## Atribusi Data
Data: Open-Meteo.com / CAMS ENSEMBLE data provider
