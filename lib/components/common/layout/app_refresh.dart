import 'package:flutter/material.dart';

import '../../../services/api/api_exception.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../utils/toast.dart';

/// Distance the pull spinner settles below the top edge.
const double kRefreshDisplacement = 48;

/// Spoken name of the pull-to-refresh gesture.
const String kRefreshLabel = 'Refresh';

/// Brand pull-to-refresh (hard refresh) around a vertical scrollable.
///
/// The spinner stays until [onRefresh] completes, so pass the store future
/// that re-calls the endpoint. The scrollable inside must use
/// [AlwaysScrollableScrollPhysics] so the gesture works on short content.
/// After the call, [failure] (e.g. `() => store.error`) is read: a message
/// is toasted and the old content stays on screen. An [ApiException] thrown
/// by [onRefresh] is toasted the same way.
class AppRefresh extends StatelessWidget {
  const AppRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.failure,
    this.edgeOffset = 0,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// Read after [onRefresh] completes; a non-empty result is toasted.
  final String? Function()? failure;

  /// Where the spinner starts, for a scrollable below a pinned header.
  final double edgeOffset;

  Future<void> _run(BuildContext context) async {
    String? message;
    try {
      await onRefresh();
      message = failure?.call();
    } on ApiException catch (e) {
      message = e.message;
    }
    if (message != null && message.isNotEmpty && context.mounted) {
      showToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.action,
      backgroundColor: AppColors.white,
      displacement: kRefreshDisplacement,
      edgeOffset: edgeOffset,
      semanticsLabel: kRefreshLabel,
      onRefresh: () => _run(context),
      child: child,
    );
  }
}
