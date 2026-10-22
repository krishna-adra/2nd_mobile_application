import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kLabelSpacing = 1.2;

/// Small uppercase heading above a group of cards ("CONTACT").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(
          label.toUpperCase(),
          style: AppText.eyebrow.copyWith(letterSpacing: _kLabelSpacing),
        ),
      ),
    );
  }
}
