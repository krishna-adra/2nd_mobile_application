import 'package:flutter/widgets.dart';

/// Corner radii: card 20, field and button 14, sheet 28. Auth screens use
/// full pills ([pill]) for fields and the primary button.
abstract final class AppRadius {
  static const double card = 20;
  static const double control = 14;
  static const double sheet = 28;
  static const double button = 12;
  static const double pill = 999;
  static const double chip = 22;
  static const double field = 8;

  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get controlRadius => BorderRadius.circular(control);
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get pillRadius => BorderRadius.circular(pill);
  static BorderRadius get sheetRadius =>
      const BorderRadius.vertical(top: Radius.circular(sheet));
}
