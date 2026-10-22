import 'package:flutter/material.dart';

import '../../../models/employer/employer_org_profile.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kIconCircle = 64;
const double _kButtonHeight = 60;
const double _kDialogPadding = 24;

/// Asks whether to remove [member] from the hiring team (board
/// App-Emp-DeleteUser). Resolves to true when confirmed.
Future<bool> confirmDeleteMember(
  BuildContext context, {
  required HiringMember member,
  required String organisation,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) =>
        _DeleteMemberDialog(member: member, organisation: organisation),
  );
  return confirmed ?? false;
}

class _DeleteMemberDialog extends StatelessWidget {
  const _DeleteMemberDialog({required this.member, required this.organisation});

  final HiringMember member;
  final String organisation;

  String get _posts {
    final count = member.managedPosts;
    if (count == 0) return 'They have no managed job posts.';
    return 'Their $count managed job ${count == 1 ? 'post' : 'posts'} will move to the account owner.';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_kDialogPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kIconCircle,
              height: _kIconCircle,
              decoration: const BoxDecoration(
                color: AppColors.errorTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                AppIcons.personRemove,
                size: 32,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                'Remove ${member.fullName}?',
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  fontSize: 18,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'They will lose access to $organisation on 2nd Careers straight away. $_posts',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium.copyWith(height: 1.55),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(_kButtonHeight),
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonRadius,
                  ),
                ),
                child: const Text('Delete user', style: AppText.button),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: JobActionButton(
                label: 'Cancel',
                style: JobActionStyle.outline,
                height: _kButtonHeight,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
