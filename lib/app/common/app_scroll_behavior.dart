import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

/// Lets mouse and trackpad drag swipeable pages and lists too, so the app
/// behaves the same on desktop and web previews as under a finger.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  /// Clamping on every platform: no stretch/glow overscroll work per frame on
  /// Android, and the same feel on desktop previews.
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? const BouncingScrollPhysics()
      : const ClampingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}
