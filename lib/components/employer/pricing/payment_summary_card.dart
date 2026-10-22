import 'package:flutter/material.dart';

import '../../../models/employer/payment_args.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const int _kReferenceTail = 10;
const String _kBlank = '-';

String _reference(String sessionId) {
  if (sessionId.isEmpty) return _kBlank;
  return sessionId.length <= _kReferenceTail ? sessionId : '...${sessionId.substring(sessionId.length - _kReferenceTail)}';
}

/// "Payment summary" of the result screens: plan, amount, billing period,
/// payment method and the reference id from the return address.
class PaymentSummaryCard extends StatelessWidget {
  const PaymentSummaryCard({super.key, required this.info, this.sessionId = '', this.providerFallback = ''});

  final PaymentSummaryInfo info;
  final String sessionId;

  /// Provider read from the return address when the app did not send one.
  final String providerFallback;

  @override
  Widget build(BuildContext context) {
    final provider = info.providerLabel.isEmpty ? providerFallback : info.providerLabel;
    final rows = [
      ('Plan', info.plan),
      ('Amount', info.amount),
      ('Billing period', info.billingPeriod),
      ('Payment method', provider),
      ('Reference', _reference(sessionId)),
    ].where((row) => row.$2.isNotEmpty).toList();
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: const Text('Payment summary', style: AppText.titleSmall)),
          const SizedBox(height: 8),
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(row.$1, style: AppText.bodyMedium),
                  const SizedBox(width: 16),
                  Flexible(child: Text(row.$2, textAlign: TextAlign.end, style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
