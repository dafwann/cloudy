import 'package:flutter/material.dart';

import '../app_shell.dart';
import '../core/motion.dart';
import '../core/theme.dart';
import '../services/local_storage_service.dart';
import '../widgets/mascot_awan.dart';
import '../widgets/scene_background.dart';

/// Layar pembuka aplikasi yang sekaligus membaca kota terakhir dari SharedPreferences.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dotsCtrl;

  @override
  void initState() {
    super.initState();
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _boot();
  }

  Future<void> _boot() async {
    final results = await Future.wait([
      Future<void>.delayed(const Duration(seconds: 2)),
      LocalStorageService().getLastCity(),
    ]);
    if (!mounted) return;
    final lastCity = results[1] as String?;
    Navigator.of(context).pushReplacement(
      smoothPageRoute(AppShell(initialCity: lastCity)),
    );
  }

  @override
  void dispose() {
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SceneBackground(
            height: screenHeight,
            sky: 'splash',
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                const MascotAwan(size: 164, mood: 'happy'),
                const SizedBox(height: 18),
                const Text(
                  'Cloudy',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: AppColors.white,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Air Quality App',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 3.2,
                    color: AppColors.white.withValues(alpha: 0.90),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Cek kualitas udara kotamu,\nkapan saja.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: AppColors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 28),
                AnimatedBuilder(
                  animation: _dotsCtrl,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) {
                        final phase = (_dotsCtrl.value - i * 0.2) % 1.0;
                        final active = phase < 0.45;
                        return AnimatedContainer(
                          duration: AppMotion.fast,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(
                              alpha: active ? 1.0 : 0.38,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
