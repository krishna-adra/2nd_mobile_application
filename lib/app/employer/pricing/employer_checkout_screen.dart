import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/employer/pricing/checkout_billing_card.dart';
import '../../../components/employer/pricing/checkout_bottom_bar.dart';
import '../../../components/employer/pricing/checkout_options_card.dart';
import '../../../components/employer/pricing/checkout_plan_card.dart';
import '../../../components/employer/pricing/checkout_skeleton.dart';
import '../../../components/employer/pricing/checkout_summary_card.dart';
import '../../../components/employer/pricing/employer_plan_guard.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../json/employer/employer_pricing_json.dart';
import '../../../models/employer/employer_currency.dart';
import '../../../models/employer/employer_plan_action.dart';
import '../../../models/employer/employer_plan_status.dart';
import '../../../models/employer/employer_pricing_plan.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_checkout_store.dart';
import '../../../store/employer/employer_pricing_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/form_error_feedback.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';
import 'open_employer_payment.dart';

const double _kCardGap = 16;
const String _kDefaultRole = 'employer';

/// Billing form, plan options and payment summary of one plan (web:
/// employer pricing-plan/[plan]). Check out creates the payment session; the
/// payment itself finishes on the hosted page.
class EmployerCheckoutScreen extends StatefulWidget {
  const EmployerCheckoutScreen({super.key, required this.plan});

  /// Name of the plan being bought, e.g. `Premium`.
  final String plan;

  @override
  State<EmployerCheckoutScreen> createState() => _EmployerCheckoutScreenState();
}

class _EmployerCheckoutScreenState extends State<EmployerCheckoutScreen> {
  final ScrollController _scroll = ScrollController();
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  /// Waits for the account summary: its country decides INR vs USD.
  Future<void> _load() async {
    final users = context.read<UserStore>();
    await users.load();
    if (!mounted) return;
    await context.read<EmployerPricingStore>().load(summary: users.summary);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Pull-to-refresh re-reads the plan status only. The billing form and the
  /// chosen options live in `EmployerCheckoutStore` and are never reset.
  Future<void> _handleRefresh() => context.read<EmployerPricingStore>().refresh(
    summary: context.read<UserStore>().summary,
  );

  void _begin(EmployerPricingJson data, EmployerPricingPlan plan) {
    final status = context.read<EmployerPricingStore>().status!;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        context.read<EmployerCheckoutStore>().start(
          plan: plan.title,
          status: status,
          rules: data.rulesFor(
            plan.title,
            status.currency,
            fromFree: status.isFreePlan,
          ),
        ),
      );
    });
  }

  /// Web: the button of the plan the employer is on (and of lower plans) has
  /// `pointer-events: none`, so its checkout is never reached from pricing.
  bool _isBlocked(
    EmployerPricingJson data,
    EmployerPlanStatus status,
    EmployerPricingPlan plan,
  ) => !EmployerPlanAction.forPlan(
    status: status,
    planTitle: plan.title,
    planTitles: data.planTitles,
    currentPlan: status.displayPlan,
  ).isEnabled;

  void _leaveBlocked(String current) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showToast(context, 'Your $current plan is already active.');
        unawaited(
          Navigator.pushReplacementNamed(context, EmployerRoutes.pricing),
        );
      });

  void _leaveForPricing() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      unawaited(
        Navigator.pushReplacementNamed(context, EmployerRoutes.pricing),
      );
    }
  });

  void _handleChangePlan() => unawaited(
    Navigator.pushReplacementNamed(context, EmployerRoutes.pricing),
  );

  Future<void> _checkout() async {
    final summary = context.read<UserStore>().summary;
    final statusEmail =
        context.read<EmployerPricingStore>().status?.email ?? '';
    final store = context.read<EmployerCheckoutStore>();
    final role = summary?.userRole ?? '';
    final handoff = await store.submit(
      email: statusEmail.isEmpty ? (summary?.email ?? '') : statusEmail,
      userRole: role.isEmpty ? _kDefaultRole : role,
    );
    if (!mounted) return;
    if (handoff == null) {
      final message = store.error;
      if (message != null) {
        showToast(context, message);
      } else if (store.errors.isNotEmpty) {
        showFormErrors(context, _scroll, errorsAtEnd: true);
      }
    } else {
      await openEmployerPayment(
        context,
        handoff: handoff,
        summary: store.paymentSummary,
        email: statusEmail.isEmpty ? (summary?.email ?? '') : statusEmail,
        userRole: role.isEmpty ? _kDefaultRole : role,
      );
    }
  }

  Widget _form(
    EmployerCheckoutStore store,
    EmployerPricingJson data,
    EmployerPricingPlan plan,
  ) {
    final rules = store.rules;
    final quote = store.quote;
    final currency = store.currency;
    return AppRefresh(
      onRefresh: _handleRefresh,
      failure: () => context.read<EmployerPricingStore>().error,
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        children: [
          CheckoutPlanCard(plan: plan, onChange: _handleChangePlan),
          if (rules != null && quote != null) ...[
            const SizedBox(height: _kCardGap),
            CheckoutOptionsCard(
              planTitle: plan.title,
              rules: rules,
              currency: currency,
              years: store.years,
              assistedJobs: store.assistedJobs,
              isAssistedAdded: store.isAssistedAdded,
              onYearsChanged: store.changeYears,
              onAssistedToggled: (isAdded) =>
                  store.setAssistedAdded(isAdded: isAdded),
              onAssistedJobsChanged: store.changeAssistedJobs,
            ),
            const SizedBox(height: _kCardGap),
            CheckoutSummaryCard(
              planTitle: plan.title,
              rules: rules,
              quote: quote,
              currency: currency,
            ),
          ],
          const SizedBox(height: _kCardGap),
          CheckoutBillingCard(
            details: store.details,
            errors: store.errors,
            isRupees: currency == EmployerCurrency.inr,
            onAddressChanged: store.setAddress,
            onLocationChanged: store.setLocation,
            onZipChanged: store.setZipCode,
            onGstExemptChanged: store.setGstExempt,
            onGstDetailsChanged: store.setGstDetails,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<EmployerPricingJson?>();
    final pricing = context.watch<EmployerPricingStore>();
    final store = context.watch<EmployerCheckoutStore>();
    final status = pricing.status;
    final plan = status == null
        ? null
        : data?.planFor(
            widget.plan,
            status.currency,
            fromFree: status.isFreePlan,
          );
    if (data != null && status != null && plan == null) _leaveForPricing();
    final isBlocked =
        data != null &&
        status != null &&
        plan != null &&
        _isBlocked(data, status, plan);
    if (isBlocked && !_started) {
      _started = true;
      _leaveBlocked(status.displayPlan);
    }
    if (data != null && plan != null && !_started) _begin(data, plan);
    final isReady =
        _started &&
        plan != null &&
        store.plan == plan.title &&
        !store.isLoading &&
        store.loadError == null;
    final isLoading =
        !isReady && store.loadError == null && pricing.error == null;
    return EmployerPlanGuard(
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Column(
          children: [
            const SubPageHeader(title: 'Check out'),
            Expanded(
              child: LoadStateView(
                loadingView: const CheckoutSkeleton(),
                isLoading: isLoading,
                hasData: isReady,
                error: store.loadError ?? pricing.error,
                onRetry: pricing.status == null
                    ? pricing.refresh
                    : () => _begin(data!, plan!),
                onRefresh: _handleRefresh,
                emptyTitle: 'Nothing to pay for',
                emptyMessage: 'Choose a plan first.',
                builder: (_) => _form(store, data!, plan!),
              ),
            ),
          ],
        ),
        // A bottom bar (not part of the body) keeps floating toasts above the Check out button.
        bottomNavigationBar: isReady
            ? CheckoutBottomBar(
                totalLabel: store.currency.hasGst
                    ? 'Total including GST'
                    : 'Total',
                total: store.currency.format(store.quote?.total ?? 0),
                onCheckout: _checkout,
                isLoading: store.isSubmitting,
              )
            : null,
      ),
    );
  }
}
