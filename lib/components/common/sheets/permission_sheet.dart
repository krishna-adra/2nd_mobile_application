import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';
import 'permission_copy.dart';

const double _kBadgeSize = 64;
const double _kIconSize = 30;
const double _kNotNowHeight = 48;

/// Friendly explainer shown before the OS permission dialog (or before
/// sending the user to settings when the OS will not ask again). Resolves to
/// true for "Allow" / "Open settings", false or null otherwise.
class PermissionSheet extends StatelessWidget {
  const PermissionSheet({
    super.key,
    required this.copy,
    required this.opensSettings,
  });

  final PermissionCopy copy;
  final bool opensSettings;

  static Future<bool?> show(
    BuildContext context, {
    required PermissionCopy copy,
    required bool opensSettings,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => PermissionSheet(copy: copy, opensSettings: opensSettings),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: _kBadgeSize,
                  height: _kBadgeSize,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryTint,
                    shape: BoxShape.circle,
                  ),
                  child: ExcludeSemantics(
                    child: Icon(
                      copy.icon,
                      size: _kIconSize,
                      color: AppColors.primary,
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
                  style: AppText.titleLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                opensSettings ? copy.blockedWhy : copy.why,
                textAlign: TextAlign.center,
                style: AppText.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              JobActionButton(
                label: opensSettings ? 'Open settings' : copy.allowLabel,
                onPressed: () => Navigator.pop(context, true),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(_kNotNowHeight),
                ),
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Not now',
                  style: AppText.labelLarge.copyWith(color: AppColors.subtle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
