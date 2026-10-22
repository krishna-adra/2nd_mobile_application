final RegExp _paidTier = RegExp('basic|premium|platinum');
final RegExp _lapsedStatus = RegExp(
  'unpaid|canceled|cancelled|incomplete|expired|trial_expired',
  caseSensitive: false,
);
final RegExp _paymentIncomplete = RegExp(
  'unpaid|trialing|trial_expired|expired|canceled|cancelled|beta',
);

/// Web `requiresUpgrade('employer', ...)`: after login an employer without a
/// plan, or whose paid plan has lapsed, is sent to the pricing page.
bool employerNeedsUpgrade({
  required String paymentStatus,
  required String pricingCategory,
}) {
  final category = pricingCategory.toLowerCase();
  if (paymentStatus == 'unpaid' && category.isEmpty) return true;
  return _paidTier.hasMatch(category) && _lapsedStatus.hasMatch(paymentStatus);
}

/// Web employer header gate: while the payment is incomplete only the pricing
/// page and sign out are available.
bool isEmployerPaymentIncomplete(String paymentStatus) =>
    _paymentIncomplete.hasMatch(paymentStatus);
