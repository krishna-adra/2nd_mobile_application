import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../../auth/labeled_checkbox.dart';

/// "Why?" sheet for a thumbs-down: pick any of the [reasons] and submit.
/// Resolves to the chosen reasons, or null when dismissed.
class ScoutFeedbackSheet extends StatefulWidget {
  const ScoutFeedbackSheet({
    super.key,
    required this.reasons,
    this.initial = const [],
  });

  final List<String> reasons;
  final List<String> initial;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<String> reasons,
    List<String> initial = const [],
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => ScoutFeedbackSheet(reasons: reasons, initial: initial),
    );
  }

  @override
  State<ScoutFeedbackSheet> createState() => _ScoutFeedbackSheetState();
}

class _ScoutFeedbackSheetState extends State<ScoutFeedbackSheet> {
  late final Set<String> _selected = {...widget.initial};

  void _toggle(String reason, bool checked) {
    setState(() => checked ? _selected.add(reason) : _selected.remove(reason));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: const Text('Why?', style: AppText.titleLarge),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final reason in widget.reasons)
              LabeledCheckbox(
                value: _selected.contains(reason),
                onChanged: (checked) => _toggle(reason, checked),
                label: reason,
              ),
            const SizedBox(height: AppSpacing.md),
            AccentButton(
              label: 'Submit',
              onPressed: () => Navigator.pop(context, _selected.toList()),
            ),
          ],
        ),
      ),
    );
  }
}
