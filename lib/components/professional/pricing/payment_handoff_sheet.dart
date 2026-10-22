import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../../utils/toast.dart';
import '../../common/buttons/accent_button.dart';

const double _kIconCircle = 64;

/// Shown when a payment must finish on the website. The web redirects to
/// Stripe or opens Razorpay's script; the app opens the hosted checkout page
/// in the browser (and keeps "Copy link" as a fallback).
Future<void> showPaymentHandoffSheet(
  BuildContext context, {
  required String url,
  required String title,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => _PaymentHandoff(url: url, title: title),
  );
}

class _PaymentHandoff extends StatelessWidget {
  const _PaymentHandoff({required this.url, required this.title});

  final String url;
  final String title;

  Future<void> _open(BuildContext context) async {
    final opened = await openUrl(
      context,
      url,
      failureMessage: 'Could not open the payment page.',
    );
    if (opened && context.mounted) Navigator.pop(context);
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    Navigator.pop(context);
    showToast(
      context,
      'Payment link copied. Paste it into your browser to pay.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kIconCircle,
              height: _kIconCircle,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                AppIcons.lock,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Payments are processed securely on the 2nd Careers website. Open the payment page to finish.',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            AccentButton(
              label: 'Open payment page',
              icon: AppIcons.openInNew,
              onPressed: () => _open(context),
            ),
            TextButton.icon(
              onPressed: () => _copy(context),
              icon: const Icon(AppIcons.link, size: 18),
              label: const Text('Copy payment link'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                minimumSize: const Size(0, 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
