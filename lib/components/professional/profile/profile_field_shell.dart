import 'package:flutter/material.dart';

import '../../common/fields/field_frame.dart';
import '../../common/fields/field_requirement.dart';

/// Profile edit field: the shared [FieldFrame] (label above, white box) around
/// an editable [child] (text input, dropdown, month picker).
class ProfileFieldShell extends StatelessWidget {
  const ProfileFieldShell({
    super.key,
    required this.label,
    required this.child,
    this.errorText,
    this.onTap,
    this.requirement = FieldRequirement.none,
  });

  final String label;
  final Widget child;
  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;

  final String? errorText;

  /// Makes the whole box tappable (month pickers).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FieldFrame(
      label: label,
      requirement: requirement,
      errorText: errorText,
      onTap: onTap,
      child: child,
    );
  }
}
