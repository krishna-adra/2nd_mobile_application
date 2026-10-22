import 'package:flutter/material.dart';

const Duration _kScrollTopDuration = Duration(milliseconds: 200);

/// Per-tab handle owned by the shell. Screens inside a [TabHost] reach it with
/// [TabHostScope.maybeOf] to reset their own sub-state when the tab is left and
/// to send every vertical scrollable of the tab back to the top.
class TabHostController {
  /// True while the tab is the visible one.
  final ValueNotifier<bool> isActive = ValueNotifier<bool>(false);

  /// Bumped each time the tab is left; screens reset sub-tabs on this.
  final ValueNotifier<int> leaveCount = ValueNotifier<int>(0);

  /// Bumped each time the tab is shown again after having been left (not on
  /// its first show); screens reset to defaults and reload on this.
  final ValueNotifier<int> revisitCount = ValueNotifier<int>(0);

  bool _wasLeft = false;
  BuildContext? _context;

  /// Sends every vertical scrollable under the tab to offset 0: a short
  /// animation when [animate] is set (re-tap), otherwise an instant jump.
  void scrollToTop({bool animate = false}) {
    final context = _context;
    if (context == null || !context.mounted) return;
    void visit(Element element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        final scrollable = element.state as ScrollableState;
        if (axisDirectionToAxis(scrollable.axisDirection) == Axis.vertical &&
            scrollable.position.pixels > 0) {
          if (animate) {
            scrollable.position.animateTo(
              0,
              duration: _kScrollTopDuration,
              curve: Curves.easeOut,
            );
          } else {
            scrollable.position.jumpTo(0);
          }
        }
      }
      element.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
  }

  /// Marks the tab shown or hidden; hiding resets scroll and notifies screens.
  void setActive({required bool active}) {
    if (isActive.value == active) return;
    isActive.value = active;
    if (!active) {
      _wasLeft = true;
      scrollToTop();
      leaveCount.value++;
    } else if (_wasLeft) {
      revisitCount.value++;
    }
  }

  void dispose() {
    isActive.dispose();
    leaveCount.dispose();
    revisitCount.dispose();
  }
}

/// Exposes the enclosing tab's [TabHostController] to its screens.
class TabHostScope extends InheritedWidget {
  const TabHostScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final TabHostController controller;

  static TabHostController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TabHostScope>()?.controller;

  @override
  bool updateShouldNotify(TabHostScope oldWidget) =>
      controller != oldWidget.controller;
}

/// Wraps one tab body: isolates its repaints and stops its tickers
/// (skeleton pulses, loaders) while the tab is not visible.
class TabHost extends StatefulWidget {
  const TabHost({super.key, required this.controller, required this.child});

  final TabHostController controller;
  final Widget child;

  @override
  State<TabHost> createState() => _TabHostState();
}

class _TabHostState extends State<TabHost> {
  @override
  Widget build(BuildContext context) {
    widget.controller._context = context;
    return RepaintBoundary(
      child: ValueListenableBuilder<bool>(
        valueListenable: widget.controller.isActive,
        child: TabHostScope(controller: widget.controller, child: widget.child),
        builder: (_, active, child) =>
            TickerMode(enabled: active, child: child!),
      ),
    );
  }
}
