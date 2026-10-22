import 'package:flutter/material.dart';

/// A tappable link inside a `Text.rich`: [text] in [style] that calls [onTap].
/// Announced to screen readers as a link.
class InlineLink extends WidgetSpan {
  InlineLink({
    required String text,
    required TextStyle style,
    required VoidCallback onTap,
  }) : super(
         alignment: PlaceholderAlignment.baseline,
         baseline: TextBaseline.alphabetic,
         child: Semantics(
           link: true,
           child: GestureDetector(
             behavior: HitTestBehavior.opaque,
             onTap: onTap,
             child: Text(text, style: style),
           ),
         ),
       );
}
