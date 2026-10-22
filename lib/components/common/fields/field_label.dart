import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'field_requirement.dart';

const String kOptionalMarker = '(optional)';
const String kRequiredMarker = '*';

/// The one label every form field uses: blue 13px semibold text followed by a
/// red `*` (required) or a muted "(optional)". Screen readers hear
/// "label, required" or "label, optional"; the visual marker is excluded from
/// semantics so it is not read twice.
class FieldLabel extends StatelessWidget {
  const FieldLabel({
    super.key,
    required this.label,
    this.requirement = FieldRequirement.none,
    this.style,
  });

  final String label;
  final FieldRequirement requirement;

  /// Overrides the default blue 13px semibold style (question titles).
  final TextStyle? style;

  /// Spoken form of the label.
  static String semanticsFor(String label, FieldRequirement requirement) =>
      switch (requirement) {
        FieldRequirement.required => '$label, required',
        FieldRequirement.optional => '$label, optional',
        FieldRequirement.none => label,
      };

  @override
  Widget build(BuildContext context) {
    final base =
        style ??
        AppText.labelLarge.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        );
    return Semantics(
      label: semanticsFor(label, requirement),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          text: label,
          style: base,
          children: [
            if (requirement == FieldRequirement.required)
              TextSpan(
                text: ' $kRequiredMarker',
                style: base.copyWith(color: AppColors.error),
              ),
            if (requirement == FieldRequirement.optional)
              TextSpan(
                text: ' $kOptionalMarker',
                style: base.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
