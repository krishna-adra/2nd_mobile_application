import 'package:flutter/widgets.dart';

import 'tab_host.dart';

/// Lets a tab screen start fresh each time its tab is selected again, like
/// the web re-mounting the page on navigation. [onTabRevisit] runs when the
/// tab becomes visible after having been left; the first show is not a
/// revisit (the screen already loads itself then).
mixin TabRevisit<T extends StatefulWidget> on State<T> {
  TabHostController? _tabHost;

  /// Reset to defaults and reload.
  void onTabRevisit();

  void _handleRevisit() {
    if (mounted) onTabRevisit();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = TabHostScope.maybeOf(context);
    if (next == _tabHost) return;
    _tabHost?.revisitCount.removeListener(_handleRevisit);
    _tabHost = next?..revisitCount.addListener(_handleRevisit);
  }

  @override
  void dispose() {
    _tabHost?.revisitCount.removeListener(_handleRevisit);
    super.dispose();
  }
}
