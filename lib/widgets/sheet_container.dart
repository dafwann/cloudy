import 'package:flutter/material.dart';
import '../core/motion.dart';
import '../core/theme.dart';

/// Kontainer sheet putih bersudut atas 32 dengan opsi animasi masuk halus.
class SheetContainer extends StatefulWidget {
  const SheetContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.animate = false,
    this.expand = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool animate;
  final bool expand;

  @override
  State<SheetContainer> createState() => _SheetContainerState();
}

class _SheetContainerState extends State<SheetContainer>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctrl;
  Animation<double>? _fade;
  Animation<Offset>? _slide;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _ctrl = AnimationController(
        vsync: this,
        duration: AppMotion.sheet,
      );
      final curved = CurvedAnimation(
        parent: _ctrl!,
        curve: AppMotion.enterCurve,
      );
      _fade = curved;
      _slide = Tween<Offset>(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(curved);
      _ctrl!.forward();
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: widget.padding,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.expand) Expanded(child: widget.child) else widget.child,
        ],
      ),
    );

    if (!widget.animate || _fade == null || _slide == null) {
      return content;
    }

    return FadeTransition(
      opacity: _fade!,
      child: SlideTransition(
        position: _slide!,
        child: content,
      ),
    );
  }
}
