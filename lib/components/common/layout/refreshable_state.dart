import 'package:flutter/material.dart';

import 'app_refresh.dart';

/// Empty or error view that can still be pulled down to refresh: the view
/// sits in an always-scrollable viewport as tall as the space it is given
/// (so views built on `Expanded` or `Center` lay out as before).
class RefreshableState extends StatelessWidget {
  const RefreshableState({
    super.key,
    required this.onRefresh,
    required this.child,
    this.failure,
    this.edgeOffset = 0,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final String? Function()? failure;
  final double edgeOffset;

  @override
  Widget build(BuildContext context) {
    return AppRefresh(
      onRefresh: onRefresh,
      failure: failure,
      edgeOffset: edgeOffset,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // Short content: it must not compete for the primary controller.
          primary: false,
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: constraints.maxHeight, child: child),
        ),
      ),
    );
  }
}
