import 'package:flutter/material.dart';

import '../../../json/employer/employer_home_json.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/buttons/accent_button.dart';
import '../../professional/jobs/job_action_button.dart';
import '../common/employer_sheet.dart';
import 'home_choice_row.dart';
import 'home_notice_banner.dart';

const double _kCancelHeight = 56;

/// A bottom sheet of radio options that resolves to the chosen value: the
/// sort and status filters ("Apply") and the job status change ("Confirm
/// change", with Cancel and a note about what the choice means).
class HomeRadioSheet extends StatefulWidget {
  const HomeRadioSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.confirmLabel,
    this.subtitle,
    this.hasCancel = false,
    this.noticeFor,
  });

  final String title;
  final String? subtitle;
  final List<HomeChoice> options;
  final String selected;
  final String confirmLabel;

  /// Adds a Cancel button under the confirm button.
  final bool hasCancel;

  /// The note shown for the chosen value, or null for none.
  final String? Function(String value)? noticeFor;

  /// Resolves to the chosen value, or null when dismissed.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required List<HomeChoice> options,
    required String selected,
    required String confirmLabel,
    String? subtitle,
    bool hasCancel = false,
    String? Function(String value)? noticeFor,
  }) {
    return EmployerSheet.show<String>(
      context,
      builder: (_) => HomeRadioSheet(
        title: title,
        subtitle: subtitle,
        options: options,
        selected: selected,
        confirmLabel: confirmLabel,
        hasCancel: hasCancel,
        noticeFor: noticeFor,
      ),
    );
  }

  @override
  State<HomeRadioSheet> createState() => _HomeRadioSheetState();
}

class _HomeRadioSheetState extends State<HomeRadioSheet> {
  late String _value = widget.selected;

  void _handleConfirm() => Navigator.pop(context, _value);

  void _handleCancel() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final notice = widget.noticeFor?.call(_value);
    return EmployerSheet(
      title: widget.title,
      subtitle: widget.subtitle,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, option) in widget.options.indexed)
              HomeChoiceRow(
                label: option.label,
                description: option.description,
                isSelected: option.value == _value,
                hasDivider: index < widget.options.length - 1,
                onTap: () => setState(() => _value = option.value),
              ),
            if (notice != null) ...[
              const SizedBox(height: AppSpacing.sm),
              HomeNoticeBanner(text: notice),
            ],
            const SizedBox(height: AppSpacing.md),
            AccentButton(label: widget.confirmLabel, onPressed: _handleConfirm),
            if (widget.hasCancel) ...[
              const SizedBox(height: AppSpacing.sm),
              JobActionButton(
                label: 'Cancel',
                style: JobActionStyle.outline,
                height: _kCancelHeight,
                onPressed: _handleCancel,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
