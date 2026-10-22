import 'package:flutter/material.dart';

import '../../../models/employer/home_post_gate.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

const double _kIconBox = 64;
const double _kIconBoxRadius = 20;
const double _kSecondaryHeight = 52;
const double _kDialogRadius = AppRadius.sheet;

typedef _Copy = ({
  String title,
  String message,
  String primary,
  String? secondary,
});

_Copy _copyFor(PostJobGate gate) => switch (gate) {
  PostJobGate.noPostsLeft => (
    title: 'Please upgrade your plan to continue posting new jobs.',
    message: 'Your current plan has no posts left. Upgrade to keep hiring.',
    primary: 'Upgrade your plan',
    secondary: 'Not now',
  ),
  PostJobGate.contactAdmin => (
    title: 'Please contact your admin or owner to purchase an additional job.',
    message: '',
    primary: 'Close',
    secondary: null,
  ),
  _ => (
    title: 'Please upgrade your plan to continue posting new jobs.',
    message: 'Your current plan cannot post new jobs. Upgrade to keep hiring.',
    primary: 'Upgrade your plan',
    secondary: 'Not now',
  ),
};

/// The prompt shown instead of the post-a-job form when the plan cannot post
/// (board App-Emp-UpgradePrompt). Resolves to true when the employer chose to
/// upgrade.
class HomeUpgradeDialog extends StatelessWidget {
  const HomeUpgradeDialog({super.key, required this.gate});

  final PostJobGate gate;

  static Future<bool?> show(BuildContext context, PostJobGate gate) {
    return showDialog<bool>(
      context: context,
      builder: (_) => HomeUpgradeDialog(gate: gate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = _copyFor(gate);
    final canUpgrade = gate != PostJobGate.contactAdmin;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_kDialogRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.section,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: _kIconBox,
                height: _kIconBox,
                decoration: BoxDecoration(
                  color: AppColors.errorTint,
                  borderRadius: BorderRadius.circular(_kIconBoxRadius),
                ),
                child: const ExcludeSemantics(
                  child: Icon(
                    AppIcons.workspace,
                    size: 32,
                    color: AppColors.actionDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                copy.title,
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  fontSize: 18,
                  height: 1.3,
                  letterSpacing: 0,
                ),
              ),
            ),
            if (copy.message.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                copy.message,
                textAlign: TextAlign.center,
                style: AppText.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AccentButton(
              label: copy.primary,
              onPressed: () => Navigator.pop(context, canUpgrade),
            ),
            if (copy.secondary != null)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(_kSecondaryHeight),
                  foregroundColor: AppColors.primaryDark,
                ),
                child: Text(
                  copy.secondary!,
                  style: AppText.button.copyWith(color: AppColors.primaryDark),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
