import 'employer_plan_rules.dart';

/// The payment summary of the checkout page, computed exactly like the web:
/// the multi-year discount applies to the plan amount only, GST to what is
/// left after the discount.
class EmployerCheckoutQuote {
  const EmployerCheckoutQuote({
    required this.years,
    required this.assistedJobs,
    required this.planAmount,
    required this.discount,
    required this.assistedAmount,
    required this.gst,
    required this.gstPercentage,
    required this.total,
  });

  factory EmployerCheckoutQuote.compute(
    EmployerPlanRules rules, {
    required int years,
    required int assistedJobs,
  }) {
    final duration = rules.isDurationEligible ? years : 1;
    final plan = rules.baseAmount * duration;
    final assisted = rules.assistedPrice * assistedJobs;
    final discount = duration > 1 ? plan * rules.discountPercent / 100 : 0;
    final gst = (plan + assisted - discount) * rules.gstPercentage / 100;
    return EmployerCheckoutQuote(
      years: duration,
      assistedJobs: assistedJobs,
      planAmount: plan,
      discount: discount,
      assistedAmount: assisted,
      gst: gst,
      gstPercentage: rules.gstPercentage,
      total: plan + assisted - discount + gst,
    );
  }

  final int years;
  final int assistedJobs;
  final num planAmount;
  final num discount;
  final num assistedAmount;
  final num gst;
  final num gstPercentage;
  final num total;
}
