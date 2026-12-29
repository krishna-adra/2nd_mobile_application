import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../../../json/professional/tour_json.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import 'tour_keys.dart';
import 'tour_step_card.dart';
import 'wait_for_tour_targets.dart';

const String _kSemanticLabel = 'Guided tour';
const double _kBackdropOpacity = 0.5;
const double _kFocusPadding = 6;
const double _kCenteredCardTop = 0.28;
const double _kScrollAlignment = 0.5;
const Duration _kFocusDuration = Duration(milliseconds: 300);
const Duration _kScrollDuration = Duration(milliseconds: 200);

/// Runs a guided tour over the current screen (web `JoyRide`). Place it
/// anywhere in the screen; it draws nothing itself. When [isActive] turns true
/// it waits for every target to be laid out, then shows the tour; when the
/// user finishes or skips it calls [onFinish]. Turning [isActive] off (or
/// leaving the screen) removes the tour without calling [onFinish].
class TourRunner extends StatefulWidget {
  const TourRunner({
    super.key,
    required this.steps,
    required this.isActive,
    required this.onFinish,
  });

  final List<TourStep> steps;
  final bool isActive;
  final VoidCallback onFinish;

  @override
  State<TourRunner> createState() => _TourRunnerState();
}

class _TourRunnerState extends State<TourRunner> {
  TutorialCoachMark? _tour;
  List<TourStep> _steps = const [];
  bool _isStarting = false;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TourRunner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _dismiss();
    super.dispose();
  }

  void _sync() {
    if (!widget.isActive) return _dismiss();
    if (_tour == null && !_isStarting && widget.steps.isNotEmpty) _start();
  }

  Future<void> _start() async {
    _isStarting = true;
    final steps = await waitForAvailableTourSteps(widget.steps);
    _isStarting = false;
    if (steps.isEmpty || !mounted || !widget.isActive) return;
    _steps = steps;
    final screen = MediaQuery.sizeOf(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kFocusDuration;
    final tour = TutorialCoachMark(
      targets: [for (var i = 0; i < steps.length; i++) _buildTarget(i, screen)],
      hideSkip: true,
      colorShadow: AppColors.heading,
      opacityShadow: _kBackdropOpacity,
      paddingFocus: _kFocusPadding,
      focusAnimationDuration: duration,
      unFocusAnimationDuration: duration,
      pulseEnable: false,
      backgroundSemanticLabel: _kSemanticLabel,
      beforeFocus: _handleBeforeFocus,
      onFinish: _handleEnd,
      onSkip: _handleSkip,
    );
    _tour = tour;
    tour.show(context: context);
  }

  TargetFocus _buildTarget(int index, Size screen) {
    final step = _steps[index];
    final key = TourKeys.byId(step.target);
    final box = key?.currentContext?.findRenderObject();
    final isLower =
        box is RenderBox &&
        box.localToGlobal(box.size.center(Offset.zero)).dy > screen.height / 2;
    final align = key == null
        ? ContentAlign.custom
        : (isLower ? ContentAlign.top : ContentAlign.bottom);
    return TargetFocus(
      identify: step.target,
      keyTarget: key,
      targetPosition: key == null
          ? TargetPosition(Size.zero, screen.center(Offset.zero))
          : null,
      shape: ShapeLightFocus.RRect,
      enableTargetTab: false, // the web blocks clicks on the target
      radius: AppRadius.control,
      contents: [
        TargetContent(
          align: align,
          customPosition: key == null
              ? CustomTargetContentPosition(
                  top: screen.height * _kCenteredCardTop,
                )
              : null,
          builder: (_, controller) => TourStepCard(
            title: step.title,
            content: step.content,
            index: index,
            total: _steps.length,
            onNext: controller.next,
            onPrevious: controller.previous,
            onSkip: controller.skip,
          ),
        ),
      ],
    );
  }

  Future<void> _handleBeforeFocus(TargetFocus target) async {
    final targetContext = target.keyTarget?.currentContext;
    if (targetContext == null) return;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kScrollDuration;
    await Scrollable.ensureVisible(
      targetContext,
      alignment: _kScrollAlignment,
      duration: duration,
    );
  }

  bool _handleSkip() {
    _handleEnd();
    return true;
  }

  void _handleEnd() {
    if (_isDismissing) return;
    _tour = null;
    widget.onFinish();
  }

  void _dismiss() {
    final tour = _tour;
    if (tour == null) return;
    _isDismissing = true;
    _tour = null;
    if (tour.isShowing) tour.finish();
    _isDismissing = false;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
