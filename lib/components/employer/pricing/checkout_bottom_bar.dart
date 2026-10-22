import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

/// Pinned bottom bar of checkout: the total, the Check out button and a note
/// that payment continues on a secure page.
class CheckoutBottomBar extends StatelessWidget {
  const CheckoutBottomBar({
    super.key,
    required this.totalLabel,
    required this.total,
    required this.onCheckout,
    required this.isLoading,
  });

  /// "Total including GST" or "Total", depending on the currency.
  final String totalLabel;
  final String total;
  final VoidCallback? onCheckout;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 30),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    totalLabel,
                    style: AppText.bodySmall.copyWith(fontSize: 12),
                  ),
                  Text(
                    total,
                    style: AppText.titleMedium.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AccentButton(
                label: 'Check out',
                loadingLabel: 'Processing…',
                icon: AppIcons.lock,
                onPressed: onCheckout,
                isLoading: isLoading,
              ),
              const SizedBox(height: 10),
              Text(
                'You will continue to our secure payment page.',
                textAlign: TextAlign.center,
                style: AppText.bodySmall.copyWith(
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
