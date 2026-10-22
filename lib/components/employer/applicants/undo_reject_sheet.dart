import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_sheet_header.dart';
import 'sheet_footer.dart';

/// Asks to revert a rejection; returns an error message, or null on success.
typedef UndoRejectConfirm = Future<String?> Function();

/// Confirmation shown when a rejected applicant is shortlisted or the
/// rejection is tapped again (web: "Unreject a professional").
class UndoRejectSheet extends StatefulWidget {
  const UndoRejectSheet({super.key, required this.onConfirm});

  final UndoRejectConfirm onConfirm;

  /// Resolves to true once the rejection was reverted.
  static Future<bool?> show(
    BuildContext context, {
    required UndoRejectConfirm onConfirm,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      builder: (_) => UndoRejectSheet(onConfirm: onConfirm),
    );
  }

  @override
  State<UndoRejectSheet> createState() => _UndoRejectSheetState();
}

class _UndoRejectSheetState extends State<UndoRejectSheet> {
  String? _error;
  bool _isBusy = false;

  Future<void> _handleYes() async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final error = await widget.onConfirm();
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isBusy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const JobSheetHeader(title: 'Unreject a professional'),
            Text(
              'Candidate has been notified that the employer has decided not to move forward with their application. Would you like to revert this decision?',
              style: AppText.bodyMedium.copyWith(height: 1.55),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  _error!,
                  style: AppText.bodySmall.copyWith(color: AppColors.error),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            SheetFooter(
              secondaryLabel: 'No',
              primaryLabel: 'Yes',
              isBusy: _isBusy,
              onSecondary: () => Navigator.pop(context),
              onPrimary: _handleYes,
            ),
          ],
        ),
      ),
    );
  }
}
