import 'package:flutter/material.dart';

import 'offline_view.dart';

/// Full-page Offline board (route `/offline`). Retrying goes back to the
/// screen that failed.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OfflineView(onRetry: () => Navigator.maybePop(context)),
    );
  }
}
