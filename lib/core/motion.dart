import 'package:flutter/material.dart';

/// Konstanta durasi dan kurva animasi bersama untuk seluruh aplikasi Cloudy.
class AppMotion {
  AppMotion._();

  // Durasi transisi UI
  static const Duration fast = Duration(milliseconds: 250);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration sheet = Duration(milliseconds: 450);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration gauge = Duration(milliseconds: 900);

  // Durasi gerak ambient
  static const Duration shimmer = Duration(milliseconds: 1400);
  static const Duration ambient = Duration(seconds: 3);

  // Kurva animasi lembut (tanpa Curves.linear)
  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve loopCurve = Curves.easeInOutCubic;
  static const Curve floatCurve = Curves.easeInOutSine;
  static const Curve bounceCurve = Curves.easeOutBack;
}

/// Membuat rute halaman dengan transisi fade dan slide halus ke atas.
Route<T> smoothPageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: AppMotion.medium,
    reverseTransitionDuration: AppMotion.fast,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.enterCurve,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
