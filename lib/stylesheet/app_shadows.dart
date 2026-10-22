import 'package:flutter/painting.dart';

/// Card elevation from the design system: a hairline plus a soft drop shadow.
abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0F10202F), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F10202F), blurRadius: 24, offset: Offset(0, 8)),
  ];
}
