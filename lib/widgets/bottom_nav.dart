import 'package:flutter/material.dart';
import '../core/motion.dart';
import '../core/theme.dart';

/// Navigasi bawah melayang dengan pill putih yang meluncur halus antar tab.
class AppBottomNav extends StatefulWidget {
  const AppBottomNav({
    super.key,
    required this.index,
    required this.onTap,
  });

  final int index;
  final ValueChanged<int> onTap;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav> {
  int? _pressedIndex;

  static const _items = [
    (icon: Icons.home_outlined, label: 'Home'),
    (icon: Icons.schedule, label: 'Riwayat'),
    (icon: Icons.info_outline, label: 'Tentang'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = constraints.maxWidth / _items.length;

          return Stack(
            alignment: Alignment.center,
            children: [
              // Pill putih meluncur tepat ke slot tab aktif tanpa menggeser ikon lain
              AnimatedPositioned(
                duration: AppMotion.medium,
                curve: AppMotion.enterCurve,
                left: widget.index * slotWidth,
                top: 8,
                bottom: 8,
                width: slotWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
              ),
              Row(
                children: List.generate(_items.length, (i) {
                  final item = _items[i];
                  final active = i == widget.index;
                  final pressed = i == _pressedIndex;

                  return Expanded(
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => _pressedIndex = i),
                      onTapUp: (_) {
                        setState(() => _pressedIndex = null);
                        widget.onTap(i);
                      },
                      onTapCancel: () => setState(() => _pressedIndex = null),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedScale(
                        scale: pressed ? 0.94 : 1.0,
                        duration: AppMotion.fast,
                        curve: AppMotion.bounceCurve,
                        child: SizedBox(
                          height: 44,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: active ? 1.08 : 1.0,
                                duration: AppMotion.medium,
                                curve: AppMotion.enterCurve,
                                child: TweenAnimationBuilder<Color?>(
                                  tween: ColorTween(
                                    end: active
                                        ? AppColors.primary
                                        : const Color(0xFF8FB3DA),
                                  ),
                                  duration: AppMotion.medium,
                                  curve: AppMotion.enterCurve,
                                  builder: (context, color, _) {
                                    return Icon(
                                      item.icon,
                                      size: 20,
                                      color: color,
                                    );
                                  },
                                ),
                              ),
                              // AnimatedSize membuat ikon bergeser halus saat label muncul/hilang
                              AnimatedSize(
                                duration: AppMotion.medium,
                                curve: AppMotion.enterCurve,
                                alignment: Alignment.centerLeft,
                                child: active
                                    ? Padding(
                                        padding: const EdgeInsets.only(left: 6),
                                        child: AnimatedOpacity(
                                          opacity: active ? 1.0 : 0.0,
                                          duration: AppMotion.fast,
                                          curve: AppMotion.enterCurve,
                                          child: Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
