import 'package:flutter/material.dart';

import '../../../app/employer/employer_routes.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

/// The Free plan prompt shown when a locked action is tapped (web modal
/// `upgrade_to_view_free_plan_locked_details`). "Upgrade your plan" opens the
/// Express checkout.
abstract final class UpgradeLockedDialog {
  static const String message = 'Please upgrade your plan.';
  static const String action = 'Upgrade your plan';
  static const String plan = 'Express';

  static Future<void> show(BuildContext context) async {
    final upgrade = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(message, style: AppText.titleSmall),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Not now'),
          ),
          SizedBox(
            width: 180,
            child: AccentButton(
              label: action,
              height: 44,
              onPressed: () => Navigator.pop(dialogContext, true),
            ),
          ),
        ],
      ),
    );
    if (upgrade == true && context.mounted) {
      await Navigator.pushNamed(
        context,
        EmployerRoutes.checkout,
        arguments: plan,
      );
    }
  }
}
