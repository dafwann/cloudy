import 'package:flutter/material.dart';

import '../core/aqi_utils.dart';
import '../core/theme.dart';
import 'aqi_pill.dart';
import 'bottom_nav.dart';
import 'gauge_aqi.dart';
import 'mascot_awan.dart';
import 'scene_background.dart';
import 'search_field.dart';
import 'sheet_container.dart';
import 'state_views.dart';

/// Layar galeri sementara untuk menguji seluruh widget & animasi Fase 4 di emulator.
class WidgetGallery extends StatefulWidget {
  const WidgetGallery({super.key});

  @override
  State<WidgetGallery> createState() => _WidgetGalleryState();
}

class _WidgetGalleryState extends State<WidgetGallery> {
  final _searchController = TextEditingController(text: 'Makassar');
  int _navIndex = 0;
  int _aqi = 30;
  bool _storm = false;
  String _mood = 'happy';

  static const _aqiPresets = [30, 80, 160, 250];
  static const _moods = ['happy', 'wave', 'mask', 'sad', 'sleep'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cat = categoryOf(_aqi);

    return Scaffold(
      backgroundColor: AppColors.soft,
      appBar: AppBar(
        title: const Text('Galeri Animasi Cloudy (Revisi Fase 4)'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.ink,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              const _SectionTitle('Kontrol Interaktif AQI & Mood'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._aqiPresets.map((val) {
                      final selected = !_storm && _aqi == val;
                      return ChoiceChip(
                        label: Text('AQI $val'),
                        selected: selected,
                        onSelected: (_) => setState(() {
                          _storm = false;
                          _aqi = val;
                          _mood = val > 100 ? 'mask' : 'happy';
                        }),
                      );
                    }),
                    ChoiceChip(
                      label: const Text('Badai'),
                      selected: _storm,
                      onSelected: (_) => setState(() {
                        _storm = true;
                        _mood = 'sad';
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _moods.map((m) {
                    return ChoiceChip(
                      label: Text(m),
                      selected: _mood == m,
                      onSelected: (_) => setState(() => _mood = m),
                    );
                  }).toList(),
                ),
              ),

              const _SectionTitle('1. SceneBackground + MascotAwan + AqiPill'),
              Stack(
                alignment: Alignment.center,
                children: [
                  SceneBackground(height: 250, aqi: _aqi, storm: _storm),
                  Column(
                    children: [
                      MascotAwan(size: 120, mood: _mood),
                      const SizedBox(height: 8),
                      AqiPill(text: '${cat.nama} · $_aqi', color: cat.warna),
                    ],
                  ),
                ],
              ),

              const _SectionTitle('2. GaugeAqi (Sweep + Jarum easeOutBack)'),
              Center(
                child: GaugeAqi(aqi: _aqi, radius: 90),
              ),

              const _SectionTitle('3. AppSearchField (Fokus & Tekan)'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSearchField(
                  controller: _searchController,
                  onSubmit: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Cari: ${_searchController.text}'),
                      ),
                    );
                  },
                ),
              ),

              const _SectionTitle('4. SheetContainer (Animasi Masuk) + Shimmer + ErrorView'),
              SheetContainer(
                animate: true,
                child: Column(
                  children: [
                    const SkeletonBlock(h: 48, radius: 18),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Expanded(child: SkeletonBlock(h: 72, radius: 18)),
                        SizedBox(width: 10),
                        Expanded(child: SkeletonBlock(h: 72, radius: 18)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ErrorView(
                      icon: Icons.wifi_off_rounded,
                      title: 'Tidak ada koneksi internet',
                      message: 'Sambungkan ke internet lalu coba lagi.',
                      onRetry: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppBottomNav(
              index: _navIndex,
              onTap: (i) => setState(() => _navIndex = i),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.deep,
        ),
      ),
    );
  }
}
