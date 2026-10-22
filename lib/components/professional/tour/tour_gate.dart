import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../json/professional/tour_json.dart';
import '../../../store/professional/tour_store.dart';
import 'tour_runner.dart';

/// A [TourRunner] that follows one tour flag ([flag], a `kShow...TourKey`),
/// the screen being on top and its data on its own, so a tab change or a flag
/// flip rebuilds this small widget instead of the whole screen around it. [S]
/// is the store that says whether the screen's data is there ([hasData]).
/// [isShowing] reads (with `context.select`) whether the screen is the visible
/// tab. The tour waits while [isBlocked] (the profile overlay) and while
/// another route (dialog, sheet, page) covers the screen, then starts again.
/// Missing stores keep it idle, so a screen built without them still works.
class TourGate<S extends ChangeNotifier> extends StatelessWidget {
  const TourGate({
    super.key,
    required this.flag,
    required this.isShowing,
    required this.hasData,
    required this.steps,
    required this.onFinish,
    this.isBlocked = false,
  });

  final String flag;
  final bool Function(BuildContext context) isShowing;
  final bool Function(S store) hasData;
  final List<TourStep> steps;
  final VoidCallback onFinish;

  /// True while a first-visit prompt that must come first (the profile
  /// overlay) is due or open.
  final bool isBlocked;

  @override
  Widget build(BuildContext context) {
    final isTourPending = context.select<TourStore?, bool>(
      (tour) => tour != null && tour.isPending(flag),
    );
    final isVisible = isShowing(context);
    final isReady = context.select<S?, bool>(
      (store) => store != null && hasData(store),
    );
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    return TourRunner(
      steps: steps,
      isActive: isTourPending && isVisible && isReady && isOnTop && !isBlocked,
      onFinish: onFinish,
    );
  }
}
