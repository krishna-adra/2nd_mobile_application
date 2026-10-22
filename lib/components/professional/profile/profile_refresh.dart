import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../store/professional/profile_store.dart';
import '../../common/layout/app_refresh.dart';
import '../../common/layout/refreshable_state.dart';

/// Pull-to-refresh for the profile pages: re-calls the profile endpoint and
/// keeps the loaded profile on screen if the call fails.
///
/// Wrap a scrollable (with always-scrollable physics) as-is; set [isStatic]
/// to wrap a short view (an empty state) that is not a scrollable itself.
class ProfileRefresh extends StatelessWidget {
  const ProfileRefresh({super.key, required this.child, this.isStatic = false});

  final Widget child;
  final bool isStatic;

  @override
  Widget build(BuildContext context) {
    final store = context.read<ProfileStore>();
    return isStatic
        ? RefreshableState(
            onRefresh: store.refresh,
            failure: () => store.error,
            child: child,
          )
        : AppRefresh(
            onRefresh: store.refresh,
            failure: () => store.error,
            child: child,
          );
  }
}
