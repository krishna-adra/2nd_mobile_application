import 'package:flutter/material.dart';

import '../../../models/employer/employer_cancel_action.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 52;
const double _kSpinnerSize = 20;
const double _kBorderWidth = 1.5;
const double _kNoteGap = 8;

/// Secondary "Cancel subscription" button under the plan action bar: outlined,
/// red text; grey and disabled with a note once there is nothing to cancel,
/// a spinner while the request runs.
class EmployerCancelButton extends StatelessWidget {
  const EmployerCancelButton({
    super.key,
    required this.action,
    required this.onPressed,
  });

  final EmployerCancelAction action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = action.isEnabled;
    final tone = enabled || action.isLoading ? AppColors.error : AppColors.muted;
    final side = BorderSide(
      color: enabled || action.isLoading ? AppColors.error : AppColors.border,
      width: _kBorderWidth,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: enabled,
          label: action.label,
          excludeSemantics: true,
          child: OutlinedButton(
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(_kButtonHeight),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
              side: side,
              foregroundColor: AppColors.error,
              disabledForegroundColor: tone,
            ),
            child: action.isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: _kSpinnerSize,
                        height: _kSpinnerSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: tone,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(action.label, style: _style(tone)),
                    ],
                  )
                : Text(action.label, style: _style(tone)),
          ),
        ),
        if (action.note.isNotEmpty) ...[
          const SizedBox(height: _kNoteGap),
          Text(
            action.note,
            textAlign: TextAlign.center,
            style: AppText.bodySmall,
          ),
        ],
      ],
    );
  }

  TextStyle _style(Color tone) =>
      AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700, color: tone);
}
