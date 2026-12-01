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

/// Layar galeri sementara untuk menguji seluruh widget Fase 4 di emulator.
class WidgetGallery extends StatefulWidget {
  const WidgetGallery({super.key});

  @override
  State<WidgetGallery> createState() => _WidgetGalleryState();
}

class _WidgetGalleryState extends State<WidgetGallery> {
  final _searchController = TextEditingController(text: 'Makassar');
  int _navIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.soft,
      appBar: AppBar(
        title: const Text('Galeri Widget Cloudy (Fase 4)'),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.ink,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              const _SectionTitle('1. SceneBackground (Baik / Sedang / Kabut / Badai / Splash)'),
              const SceneBackground(height: 180, aqi: 30),
              const SizedBox(height: 8),
              const SceneBackground(height: 180, aqi: 80),
              const SizedBox(height: 8),
              const SceneBackground(height: 180, aqi: 168),
              const SizedBox(height: 8),
              const SceneBackground(height: 180, storm: true),
              const SizedBox(height: 8),
              const SceneBackground(height: 180, sky: 'splash'),

              const _SectionTitle('2. MascotAwan (happy, wave, mask, sad, sleep)'),
              const Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  MascotAwan(size: 100, mood: 'happy'),
                  MascotAwan(size: 100, mood: 'wave'),
                  MascotAwan(size: 100, mood: 'mask'),
                  MascotAwan(size: 100, mood: 'sad'),
                  MascotAwan(size: 100, mood: 'sleep'),
                ],
              ),

              const _SectionTitle('3. GaugeAqi (42 dan 168)'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GaugeAqi(aqi: 42, radius: 64),
                  GaugeAqi(aqi: 168, radius: 64),
                ],
              ),

              const _SectionTitle('4. AppSearchField'),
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

              const _SectionTitle('5. AqiPill'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: aqiCategories
                      .map((c) => AqiPill(text: c.nama, color: c.warna))
                      .toList(),
                ),
              ),

              const _SectionTitle('6. SheetContainer + SkeletonBlock + ErrorView'),
              SheetContainer(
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
