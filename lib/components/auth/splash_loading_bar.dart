import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';

const Duration _kSweep = Duration(milliseconds: 1400);
const double _kTrackWidth = 160;
const double _kTrackHeight = 4;
const double _kFillWidth = _kTrackWidth * 0.4;

/// Thin indeterminate bar: a white segment sweeps across a faint track.
/// Only a transform animates, so it never re-lays out.
class SplashLoadingBar extends StatefulWidget {
  const SplashLoadingBar({super.key});

  @override
  State<SplashLoadingBar> createState() => _SplashLoadingBarState();
}

class _SplashLoadingBarState extends State<SplashLoadingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _kSweep,
  );
  late final Animation<double> _offset = Tween<double>(
    begin: -_kFillWidth,
    end: _kTrackWidth,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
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
      label: 'Loading',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_kTrackHeight / 2),
          child: Container(
            width: _kTrackWidth,
            height: _kTrackHeight,
            color: AppColors.white.withValues(alpha: 0.35),
            alignment: Alignment.centerLeft,
            child: AnimatedBuilder(
              animation: _offset,
              builder: (_, child) => Transform.translate(
                offset: Offset(_offset.value, 0),
                child: child,
              ),
              child: const SizedBox(
                width: _kFillWidth,
                height: _kTrackHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
