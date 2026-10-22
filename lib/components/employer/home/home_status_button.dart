import 'package:flutter/material.dart';

import '../../../models/employer/home_job_status.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 48;
const double _kDotSize = 10;

/// The job card's status control: a coloured dot, the current status and a
/// chevron. A closed job cannot change, so it shows no chevron and ignores taps.
class HomeStatusButton extends StatelessWidget {
  const HomeStatusButton({
    super.key,
    required this.status,
    required this.onTap,
  });

  final HomeJobStatus status;
  final VoidCallback onTap;

  Color get _dot => switch (status) {
    HomeJobStatus.opened => AppColors.success,
    HomeJobStatus.paused => AppColors.warning,
    HomeJobStatus.closed => AppColors.subtle,
  };

  @override
  Widget build(BuildContext context) {
    final canChange = status.canChange;
    return Semantics(
      container: true,
      button: canChange,
      label: canChange
          ? 'Job status, ${status.label}. Change'
          : 'Job status, ${status.label}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
          side: const BorderSide(color: AppColors.borderStrong),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
          onTap: canChange ? onTap : null,
          child: Container(
            height: _kButtonHeight,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Container(
                  width: _kDotSize,
                  height: _kDotSize,
                  decoration: BoxDecoration(
                    color: _dot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status.label,
                    style: AppText.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (canChange)
                  const Icon(
                    AppIcons.expandMore,
                    size: 20,
                    color: AppColors.ink,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
