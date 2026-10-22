import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kSpinnerSize = 56;

/// "Verifying payment" state shown while the status endpoint is polled.
class PaymentVerifyingView extends StatelessWidget {
  const PaymentVerifyingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: _kSpinnerSize,
              height: _kSpinnerSize,
              child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.primary, backgroundColor: AppColors.primaryTint),
            ),
            SizedBox(height: AppSpacing.lg),
            Text('Verifying payment…', textAlign: TextAlign.center, style: AppText.titleLarge),
            SizedBox(height: AppSpacing.xs),
            Text('This takes a few seconds. Please keep the app open.', textAlign: TextAlign.center, style: AppText.bodyMedium),
          ],
        ),
      ),
    );
  }
}
