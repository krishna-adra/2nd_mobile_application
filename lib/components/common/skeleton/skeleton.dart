import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';

const Duration _kPulse = Duration(milliseconds: 1100);

/// Wraps a group of skeleton shapes so they pulse together. Without this
/// wrapper the shapes still draw, just without motion. Honors the system
/// "reduce motion" setting. Announced to screen readers as "Loading".
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child, this.label = 'Loading'});

  final Widget child;
  final String label;

  /// The current pulse colour for shapes inside a [Skeleton].
  static Animation<Color?>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonScope>()?.color;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _kPulse,
  );
  late final Animation<Color?> _color = ColorTween(
    begin: AppColors.border,
    end: AppColors.surface,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      container: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: _SkeletonScope(color: _color, child: widget.child),
        ),
      ),
    );
  }
}

class _SkeletonScope extends InheritedWidget {
  const _SkeletonScope({required this.color, required super.child});

  final Animation<Color?> color;

  @override
  bool updateShouldNotify(_SkeletonScope oldWidget) => color != oldWidget.color;
}
