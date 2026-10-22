import 'package:flutter/material.dart';

import '../../../models/employer/employer_plan_status.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const String _kCancelTitle = 'Cancel your subscription?';
const String _kCancelBody =
    'Upon cancellation, you will retain full access until the end of your current billing period. '
    'After this, your subscription will not renew automatically.';
const String _kBothLeft =
    'Looks like you still have some assisted search and job posts left on your current plan. '
    'You might want to make use of them before upgrading, as unused posts won’t carry over to the new plan';
const String _kAssistedLeft =
    'Looks like you still have some assisted search left on your current plan. '
    'You might want to make use of them before upgrading, as they won’t carry over to the new plan.';
const String _kPostsLeft =
    'Looks like you still have some job posts left on your current plan. '
    'You might want to make use of them before upgrading, as unused posts won’t carry over to the new plan';

/// The warning text of a plan change, from what the current plan has left
/// (web: `change_subscription_warning`).
String planChangeWarning(EmployerPlanStatus status) {
  final hasAssisted = status.assistedJobsLeft > 0;
  final hasPosts = status.jobsLeft > 0;
  if (hasAssisted && hasPosts) return _kBothLeft;
  return hasAssisted ? _kAssistedLeft : _kPostsLeft;
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String keepLabel,
  required String proceedLabel,
  Color proceedColor = AppColors.action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title, style: AppText.titleSmall),
      content: Text(message, style: AppText.bodyMedium),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(keepLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(foregroundColor: proceedColor),
          child: Text(proceedLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Asks before cancelling the subscription; true when the employer confirms.
Future<bool> confirmCancelSubscription(BuildContext context) => _confirm(
  context,
  title: _kCancelTitle,
  message: _kCancelBody,
  keepLabel: 'Keep plan',
  proceedLabel: 'Cancel subscription',
  proceedColor: AppColors.error,
);

/// Warns that unused posts do not carry over; true when the employer goes on.
Future<bool> confirmPlanChange(
  BuildContext context,
  EmployerPlanStatus status,
) => _confirm(
  context,
  title: 'Change your plan?',
  message: planChangeWarning(status),
  keepLabel: 'Cancel',
  proceedLabel: 'Proceed',
);
