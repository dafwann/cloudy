import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/motion.dart';
import '../core/theme.dart';
import '../models/city_report.dart';
import '../models/history_item.dart';
import '../services/api_service.dart';
import '../services/history_database.dart';
import '../services/local_storage_service.dart';
import '../widgets/aqi_pill.dart';
import '../widgets/gauge_aqi.dart';
import '../widgets/mascot_awan.dart';
import '../widgets/scene_background.dart';
import '../widgets/search_field.dart';
import '../widgets/sheet_container.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';

/// Layar utama untuk mencari kota dan menampilkan indeks kualitas udara terkini.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.initialCity,
    required this.searchRequest,
    this.apiService,
    this.onSearchSuccess,
  });

  final String? initialCity;
  final ValueNotifier<String?> searchRequest;
  final ApiService? apiService;
  final VoidCallback? onSearchSuccess;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ApiService _api;
  final _storage = LocalStorageService();
  final _controller = TextEditingController();

  Future<CityReport>? _future;
  String _lastQuery = '';

  static const _suggestions = [
    'Jakarta',
    'Makassar',
    'Surabaya',
    'Bandung',
    'Medan',
  ];

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
    widget.searchRequest.addListener(_onExternalSearch);

    final initial = widget.initialCity?.trim();
    if (initial != null && initial.isNotEmpty) {
      _controller.text = initial;
      _search(initial);
    } else {
      _loadLastCityFallback();
    }
  }

  Future<void> _loadLastCityFallback() async {
    final last = await _storage.getLastCity();
    if (!mounted || _future != null) return;
    if (last != null && last.trim().isNotEmpty) {
      _controller.text = last;
      _search(last);
    }
  }

  void _onExternalSearch() {
    final city = widget.searchRequest.value;
    if (city == null || city.trim().isEmpty) return;
    widget.searchRequest.value = null;
    _controller.text = city;
    _search(city);
  }

  Future<void> _search(String input) async {
    final city = input.trim();
    if (city.isEmpty) return;

    FocusManager.instance.primaryFocus?.unfocus();
    _lastQuery = city;

    // Memulai fetch di luar build/builder agar aman terhadap rebuild FutureBuilder.
    final future = _api.fetchReport(city);
    setState(() {
      _future = future;
    });

    try {
      final report = await future;
      if (!mounted) return;
      await _storage.saveLastCity(report.place.name);
      await HistoryDatabase.instance.insertOrReplace(
        HistoryItem(
          kota: report.place.name,
          aqi: report.air.aqi,
          waktu: HistoryItem.formatWaktu(DateTime.now()),
        ),
      );
      widget.onSearchSuccess?.call();
    } catch (_) {
      // Jika gagal, jangan simpan ke SharedPreferences maupun SQLite.
    }
  }

  @override
  void dispose() {
    widget.searchRequest.removeListener(_onExternalSearch);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isCompact = media.size.height < 700;
    final sceneHeight = isCompact ? 304.0 : 340.0;
    final sheetTop = sceneHeight - 14.0;
    final searchTop = math.max(36.0, media.padding.top + 10.0);
    final heroTop = searchTop + 56.0;
    final heroHeight = (sheetTop - heroTop - 6.0).clamp(150.0, 220.0);

    return FutureBuilder<CityReport>(
      future: _future,
      builder: (context, snapshot) {
        final isWaiting =
            _future != null && snapshot.connectionState == ConnectionState.waiting;
        final isError = _future != null && !isWaiting && snapshot.hasError;
        final report =
            (_future != null && !isWaiting && snapshot.hasData) ? snapshot.data : null;

        final sceneAqi = report?.air.aqi ?? 30;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Latar pemandangan dinamis di bagian atas
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SceneBackground(
                height: sceneHeight,
                aqi: sceneAqi,
                storm: isError,
              ),
            ),
            if (isWaiting)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: sceneHeight,
                child: Container(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),

            // Scrim lembut di belakang teks hero agar teks putih selalu kontras terbaca
            if (report != null && !isWaiting && !isError)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: sceneHeight * 0.85,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.deep.withValues(alpha: 0.26),
                        AppColors.deep.withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

            // Area konten hero di antara search bar dan sheet putih
            Positioned(
              top: heroTop,
              left: 20,
              right: 20,
              height: heroHeight,
              child: _buildHero(
                isWaiting: isWaiting,
                isError: isError,
                report: report,
                isCompact: isCompact,
              ),
            ),

            // Kolom pencarian di bagian atas
            Positioned(
              top: searchTop,
              left: 16,
              right: 16,
              child: AppSearchField(
                controller: _controller,
                enabled: !isWaiting,
                onSubmit: () => _search(_controller.text),
              ),
            ),

            // Sheet putih dengan sudut atas 32
            Positioned.fill(
              top: sheetTop,
              child: SheetContainer(
                animate: true,
                expand: true,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 112),
                  child: Column(
                    children: [
                      _buildSheetBody(
                        isWaiting: isWaiting,
                        isError: isError,
                        error: snapshot.error,
                        report: report,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Data: Open-Meteo.com / CAMS ENSEMBLE data provider',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHero({
    required bool isWaiting,
    required bool isError,
    required CityReport? report,
    required bool isCompact,
  }) {
    final heroMascotSize = isCompact ? 112.0 : 128.0;

    if (isWaiting) {
      return Center(
        child: MascotAwan(size: heroMascotSize, mood: 'happy'),
      );
    }

    if (isError) {
      return Center(
        child: MascotAwan(size: heroMascotSize, mood: 'sad'),
      );
    }

    if (report == null) {
      return Center(
        child: MascotAwan(size: heroMascotSize, mood: 'wave'),
      );
    }

    final air = report.air;
    final cat = air.category;
    final hasRegion =
        report.place.region != null && report.place.region!.isNotEmpty;

    const heroShadow = [
      Shadow(
        color: Color(0x450B2447),
        blurRadius: 10,
        offset: Offset(0, 2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: 18,
              color: AppColors.white,
              shadows: heroShadow,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                report.place.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                  color: AppColors.white,
                  shadows: heroShadow,
                ),
              ),
            ),
          ],
        ),
        if (hasRegion) ...[
          const SizedBox(height: 1),
          Text(
            report.place.region!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.15,
              color: AppColors.white.withValues(alpha: 0.92),
              shadows: heroShadow,
            ),
          ),
        ],
        const SizedBox(height: 1),
        Text(
          air.timeLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
            color: AppColors.white.withValues(alpha: 0.85),
            shadows: heroShadow,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${air.aqi}',
                            style: TextStyle(
                              fontFamily: AppFonts.number,
                              fontSize: isCompact ? 68 : 82,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              height: 0.92,
                              color: AppColors.white,
                              shadows: heroShadow,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'US AQI',
                              style: TextStyle(
                                fontSize: isCompact ? 13 : 15,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.4,
                                color: AppColors.white.withValues(alpha: 0.92),
                                shadows: heroShadow,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    AqiPill(text: cat.nama, color: cat.warna),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              MascotAwan(
                size: isCompact ? 96 : 116,
                mood: air.aqi > 100 ? 'mask' : 'happy',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSheetBody({
    required bool isWaiting,
    required bool isError,
    required Object? error,
    required CityReport? report,
  }) {
    if (isWaiting) {
      return _buildLoadingSheet();
    }

    if (isError) {
      final msg = friendly(error ?? 'Terjadi kesalahan');
      final lower = msg.toLowerCase();
      final isNetwork = lower.contains('internet') || lower.contains('koneksi');
      final hint = isNetwork
          ? 'Sambungkan ke internet lalu coba lagi.'
          : 'Periksa ejaan nama kota lalu coba lagi.';

      return ErrorView(
        icon: isNetwork ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
        title: msg,
        message: hint,
        onRetry: () => _search(_lastQuery.isNotEmpty ? _lastQuery : _controller.text),
      );
    }

    if (report == null) {
      return _buildInitialSheet();
    }

    return _buildSuccessSheet(report);
  }

  Widget _buildInitialSheet() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Cari kota untuk memulai',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Lihat indeks kualitas udara & cuaca terkini',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.soft.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line, width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kota terakhir dimuat otomatis',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tersimpan di SharedPreferences',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Coba cari',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _suggestions.map((city) {
            return ActionChip(
              avatar: const Icon(
                Icons.north_east_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              label: Text(
                city,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              backgroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.line, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              onPressed: () {
                _controller.text = city;
                _search(city);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLoadingSheet() {
    return const Column(
      children: [
        SizedBox(height: 6),
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Mengambil data kualitas udara…',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 18),
        SkeletonBlock(h: 56, radius: 18),
        SizedBox(height: 14),
        SkeletonBlock(h: 148, radius: 22),
        SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: SkeletonBlock(h: 84, radius: 18)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBlock(h: 84, radius: 18)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBlock(h: 84, radius: 18)),
            SizedBox(width: 8),
            Expanded(child: SkeletonBlock(h: 84, radius: 18)),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessSheet(CityReport report) {
    final air = report.air;
    final weather = report.weather;
    final cat = air.category;

    final pm25Text = air.pm25 != null ? air.pm25!.toStringAsFixed(1) : '-';
    final tempText = weather?.temperature != null
        ? '${weather!.temperature!.round()}°C'
        : '-';
    final windText = weather?.windSpeed != null
        ? '${weather!.windSpeed!.round()} km/h'
        : '-';
    final humidityText = weather?.humidity != null
        ? '${weather!.humidity!.round()}%'
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Kartu saran kategori
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cat.warna.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cat.warna.withValues(alpha: 0.22),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: cat.warna,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.white,
                  size: 17,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  cat.saran,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Kartu putih bersih berisi GaugeAqi
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.line, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Skala US AQI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Dominan: ${air.dominantPollutant}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: GaugeAqi(aqi: air.aqi, radius: 88),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. 4 chip ringkas PM2.5, Suhu, Angin, Lembap
        Row(
          children: [
            Expanded(
              child: _MetricChip(
                icon: Icons.cloud_outlined,
                value: pm25Text,
                label: 'PM2.5 µg/m³',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetricChip(
                icon: Icons.thermostat_outlined,
                value: tempText,
                label: 'Suhu',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetricChip(
                icon: Icons.air,
                value: windText,
                label: 'Angin',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _MetricChip(
                icon: Icons.water_drop_outlined,
                value: humidityText,
                label: 'Lembap',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4. Tombol Lihat detail
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                smoothPageRoute(DetailScreen(report: report)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Lihat detail',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.soft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w400,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
