import 'package:flutter/widgets.dart';

/// 4-pt spacing grid. Screen gutter 20, card padding 16, gap between cards 12,
/// gap between sections 28.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double gutter = 20;
  static const double lg = 24;
  static const double section = 28;
  static const double xl = 32;

  static const double cardPadding = md;
  static const double cardGap = sm;

  static const screenPadding = EdgeInsets.symmetric(horizontal: gutter);
}
