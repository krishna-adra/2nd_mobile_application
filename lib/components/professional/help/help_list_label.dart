import 'package:flutter/material.dart';

import '../../../stylesheet/app_text.dart';

const double _kLabelSpacing = 0.8;

/// Small uppercase heading over a group of help videos ("All videos", "Up next").
class HelpListLabel extends StatelessWidget {
  const HelpListLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        label.toUpperCase(),
        style: AppText.labelLarge.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: _kLabelSpacing,
          color: AppText.bodySmall.color,
        ),
      ),
    );
  }
}
