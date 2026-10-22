import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// Asks "Cancel payment?" when the employer leaves the payment page; true
/// when they confirm.
Future<bool> confirmCancelPayment(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Cancel payment?', style: AppText.titleSmall),
      content: const Text('Your payment is not complete. If you leave now, you will not be charged.', style: AppText.bodyMedium),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Continue paying')),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.action),
          child: const Text('Cancel payment'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
