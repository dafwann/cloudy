import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/aqi_utils.dart';
import '../core/motion.dart';
import '../core/theme.dart';
import '../widgets/mascot_awan.dart';
import '../widgets/sheet_container.dart';

/// Layar edukasi mengenai indeks AQI, kategori, polutan, dan info aplikasi.
class TentangScreen extends StatefulWidget {
  const TentangScreen({super.key});

  @override
  State<TentangScreen> createState() => _TentangScreenState();
}

class _TentangScreenState extends State<TentangScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _tabs = [
    (
      chip: 'AQI',
      title: 'Apa itu AQI?',
      subtitle: 'Air Quality Index: angka tunggal pengganti banyak data polutan.',
    ),
    (
      chip: 'Kategori',
      title: 'Kategori & Warna',
      subtitle: 'Skala US AQI yang dipakai aplikasi.',
    ),
    (
      chip: 'Polutan',
      title: 'Polutan',
      subtitle: 'Zat-zat yang diukur untuk menghitung AQI.',
    ),
    (
      chip: 'Aplikasi',
      title: 'Tentang Cloudy',
      subtitle: 'Informasi aplikasi dan sumber data.',
    ),
  ];

  void _selectTab(int index) {
    setState(() => _pageIndex = index);
    _pageController.animateToPage(
      index,
      duration: AppMotion.medium,
      curve: AppMotion.enterCurve,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = math.max(34.0, MediaQuery.of(context).padding.top + 10.0);
    final header = _tabs[_pageIndex];

    return Stack(
      fit: StackFit.expand,
      children: [
        // Header band gradien Deep (#3B9CFF -> #0B2F6B) dengan 2 awan transparan & maskot
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 170,
          child: CustomPaint(
            painter: _DeepHeaderPainter(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, topPad, 16, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          header.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          header.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.white.withValues(alpha: 0.90),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const MascotAwan(size: 72, mood: 'happy'),
                ],
              ),
            ),
          ),
        ),

        // Sheet putih mulai dari y = 150
        Positioned.fill(
          top: 150,
          child: SheetContainer(
            expand: true,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              children: [
                // Segmented chips untuk memilih 4 sub-halaman (semua tampil tanpa terpotong)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line, width: 1.2),
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final active = i == _pageIndex;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _selectTab(i),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: AppMotion.fast,
                            curve: AppMotion.enterCurve,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? AppColors.primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _tabs[i].chip,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: active ? AppColors.white : AppColors.ink,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    children: const [
                      _ApaItuAqiPage(),
                      _KategoriWarnaPage(),
                      _PolutanPage(),
                      _AplikasiPage(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ApaItuAqiPage extends StatelessWidget {
  const _ApaItuAqiPage();

  @override
  Widget build(BuildContext context) {
    const markers = ['0', '50', '100', '150', '200', '300', '500'];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'AQI mengubah kadar polutan di udara menjadi satu angka 0–500. '
            'Makin tinggi angkanya, makin tercemar udara dan makin besar risiko bagi kesehatan.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 18),

          // Bar skala berwarna 6 segmen dengan ujung membulat
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 18,
              child: Row(
                children: aqiCategories
                    .map(
                      (c) => Expanded(
                        child: Container(color: c.warna),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: markers
                .map(
                  (m) => Text(
                    m,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),

          const Text(
            'Cara membaca di aplikasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),

          const _ReadStepCard(
            icon: Icons.search_rounded,
            title: '1. Angka',
            desc: 'Nilai AQI tertinggi dari semua polutan di lokasimu.',
          ),
          const SizedBox(height: 10),
          const _ReadStepCard(
            icon: Icons.eco_outlined,
            title: '2. Kategori',
            desc: 'Angka dikelompokkan jadi 6 tingkat, dari Baik sampai Berbahaya.',
          ),
          const SizedBox(height: 10),
          const _ReadStepCard(
            icon: Icons.wb_sunny_outlined,
            title: '3. Warna',
            desc: 'Hijau sampai maroon; tampilan dan maskot ikut berubah.',
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line, width: 1.2),
            ),
            child: const Text(
              'Polutan dengan nilai AQI tertinggi disebut polutan dominan, '
              'dan ia menentukan angka akhir.',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                height: 1.4,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadStepCard extends StatelessWidget {
  const _ReadStepCard({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KategoriWarnaPage extends StatelessWidget {
  const _KategoriWarnaPage();

  static const _ranges = [
    '0–50',
    '51–100',
    '101–150',
    '151–200',
    '201–300',
    '301–500',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 112),
      itemCount: aqiCategories.length,
      itemBuilder: (context, index) {
        final cat = aqiCategories[index];
        final isHappy = index < 3;
        final displayName = index == 2
            ? 'Tidak sehat (kelompok sensitif)'
            : cat.namaPanjang;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.line, width: 1.2),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    width: 6,
                    decoration: BoxDecoration(
                      color: cat.warna,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(19),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: cat.warna,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isHappy
                            ? Icons.sentiment_satisfied_alt_rounded
                            : Icons.sentiment_dissatisfied_rounded,
                        color: AppColors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _ranges[index],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cat.warna,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            cat.saran,
                            style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.35,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PolutanPage extends StatelessWidget {
  const _PolutanPage();

  static const _pollutants = [
    (
      short: 'PM2.5',
      title: 'PM2.5',
      desc:
          'Partikel sangat halus ≤2,5 µm dari asap kendaraan dan pembakaran, bisa masuk jauh ke paru-paru.',
      color: AppColors.aqiUnhealthy,
    ),
    (
      short: 'PM10',
      title: 'PM10',
      desc:
          'Partikel kasar ≤10 µm seperti debu jalan dan konstruksi.',
      color: AppColors.aqiSensitive,
    ),
    (
      short: 'O3',
      title: 'O3 · Ozon',
      desc:
          'Gas permukaan hasil reaksi polusi dan sinar matahari.',
      color: AppColors.aqiModerate,
    ),
    (
      short: 'NO2',
      title: 'NO2',
      desc:
          'Gas dari knalpot dan pembakaran bahan bakar.',
      color: AppColors.blue,
    ),
    (
      short: 'SO2',
      title: 'SO2',
      desc:
          'Gas dari industri dan pembakaran batu bara atau minyak.',
      color: AppColors.aqiVeryUnhealthy,
    ),
    (
      short: 'CO',
      title: 'CO',
      desc:
          'Gas tak berbau dari pembakaran tidak sempurna.',
      color: AppColors.muted,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 112),
      itemCount: _pollutants.length,
      itemBuilder: (context, index) {
        final item = _pollutants[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    item.short,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.desc,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AplikasiPage extends StatelessWidget {
  const _AplikasiPage();

  static const _techs = [
    'Flutter',
    'http',
    'FutureBuilder',
    'SharedPreferences',
    'SQLite',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: MascotAwan(size: 112, mood: 'happy')),
          const SizedBox(height: 8),
          const Text(
            'Cloudy',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Air Quality App · v1.0',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Aplikasi pengecek kualitas udara untuk tugas individu Pemrograman Mobile: '
            'REST API, FutureBuilder, dan penyimpanan lokal.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Sumber data',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Open-Meteo Air Quality (model CAMS), cuaca dari Open-Meteo Forecast. '
            'Angka berupa perkiraan model beresolusi kasar, bukan ukuran stasiun di titik kotamu.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Dibuat dengan',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _techs
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.soft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line, width: 1.2),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.favorite_border_rounded,
                  color: AppColors.aqiUnhealthy,
                  size: 22,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Informasi bersifat umum dan bukan pengganti saran medis.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Data: Open-Meteo.com / CAMS ENSEMBLE data provider',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeepHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.blue, AppColors.deep],
        ).createShader(rect),
    );

    final cloudPaint = Paint()..color = AppColors.white.withValues(alpha: 0.22);
    _drawCloud(canvas, Offset(size.width * 0.16, size.height * 0.68), 0.9, cloudPaint);
    _drawCloud(canvas, Offset(size.width * 0.85, size.height * 0.30), 1.0, cloudPaint);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 64 * scale, height: 22 * scale),
        Radius.circular(11 * scale),
      ),
      paint,
    );
    canvas.drawCircle(
      center + Offset(-12 * scale, -8 * scale),
      13 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(2 * scale, -13 * scale),
      16 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(15 * scale, -7 * scale),
      11 * scale,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
