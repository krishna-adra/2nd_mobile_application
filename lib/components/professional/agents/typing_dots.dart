import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';

const int _kDotCount = 3;
const double _kDotSize = 8;
const Duration _kCycle = Duration(milliseconds: 900);

/// Three pulsing dots shown while Navi is answering. Fades only (opacity).
class TypingDots extends StatefulWidget {
  const TypingDots({super.key});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _kCycle,
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Navi is typing',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < _kDotCount; i++)
                Padding(
                  padding: EdgeInsets.only(right: i == _kDotCount - 1 ? 0 : 5),
                  child: Opacity(
                    opacity: 0.3 + 0.7 * _pulse(i),
                    child: Container(
                      width: _kDotSize,
                      height: _kDotSize,
                      decoration: const BoxDecoration(
                        color: AppColors.muted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  double _pulse(int index) {
    final phase = (_controller.value - index / _kDotCount) % 1.0;
    return phase < 0.5 ? phase * 2 : (1 - phase) * 2;
  }
}
