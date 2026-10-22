import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/skeleton/plan_skeleton.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../components/professional/pricing/payment_handoff_sheet.dart';
import '../../../components/professional/pricing/plan_action_bar.dart';
import '../../../components/professional/pricing/plan_card.dart';
import '../../../components/professional/pricing/plan_info_banner.dart';
import '../../../components/professional/pricing/plan_soon_row.dart';
import '../../../components/professional/pricing/plan_status_chip.dart';
import '../../../components/professional/pricing/plan_tab_selector.dart';
import '../../../json/professional/pricing_json.dart';
import '../../../models/professional/pricing_plan.dart';
import '../../../models/professional/professional_plan.dart';
import '../../../models/professional/subscription_status.dart';
import '../../../store/professional/pricing_store.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';

const double _kSectionGap = 18;
const String _kSoonPlan = 'Platinum';
const String _fallbackError = 'Something went wrong. Please try again.';

/// Plan comparison (web: the upgrade page). Professionals see "Coming soon"
/// until `checkout_open` is switched on in `pricing.json`.
class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  int? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Waits for the account summary: its country decides the currency.
  Future<void> _load() async {
    final users = context.read<UserStore>();
    await users.load();
    if (!mounted) return;
    unawaited(
      context.read<PricingStore>().resetAndLoad(
        country: users.summary?.country ?? '',
      ),
    );
  }

  /// Pull-to-refresh: the subscription status and the account's plan name.
  Future<void> _handleRefresh() async {
    final users = context.read<UserStore>();
    final pricing = context.read<PricingStore>();
    await users.refresh();
    await pricing.refresh(country: users.summary?.country ?? '');
  }

  int _initialIndex(List<PricingPlan> plans) {
    final popular = plans.indexWhere((p) => p.isPopular);
    return popular < 0 ? 0 : popular;
  }

  Future<void> _subscribe(PricingStore store, PricingPlan plan) async {
    final url = await store.subscribe(plan.title);
    if (!mounted) return;
    if (url == null) {
      showToast(context, store.error ?? _fallbackError);
    } else {
      await showPaymentHandoffSheet(
        context,
        url: url,
        title: 'Complete your subscription',
      );
    }
  }

  Future<void> _cancel(PricingStore store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel subscription?'),
        content: const Text(
          'Your plan stays active until the current period ends.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep plan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel plan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final done = await store.cancel();
    if (!mounted) return;
    showToast(
      context,
      done ? 'Subscription cancelled.' : (store.error ?? _fallbackError),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<PricingJson?>();
    final store = context.watch<PricingStore>();
    final current = ProfessionalPlan.fromSources(
      summary: context.watch<UserStore>().summary,
      status: store.status,
    );
    final plans = data?.plans ?? const <PricingPlan>[];
    final status = store.status;
    final index = plans.isEmpty ? 0 : (_selected ?? _initialIndex(plans));
    final plan = plans.isEmpty ? null : plans[index];
    final currentIndex = current.isRunning
        ? plans.indexWhere((p) => current.isPlan(p.title))
        : -1;
    final isCurrent = plan != null && currentIndex == index;
    final checkoutOpen = data?.isCheckoutOpen ?? false;
    final soonIndex = checkoutOpen ? null : _soonIndex(plans);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const SubPageHeader(title: 'Upgrade'),
          Expanded(
            child: plan == null
                ? const PlanSkeleton()
                : AppRefresh(
                    onRefresh: _handleRefresh,
                    failure: () => store.error,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.md,
                        AppSpacing.gutter,
                        AppSpacing.lg,
                      ),
                      children: [
                        if (current.hasPlan) ...[
                          PlanInfoBanner(
                            message: 'You’re on the ${current.planLabel}',
                            chip: PlanStatusChip(
                              plan: current,
                              label: current.state.label,
                            ),
                          ),
                          const SizedBox(height: _kSectionGap),
                        ],
                        Semantics(
                          header: true,
                          child: Text(
                            'Choose your plan',
                            style: AppText.displaySmall.copyWith(height: 1.15),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Get matched faster and talk to an advisor.',
                          style: AppText.bodyLarge.copyWith(
                            color: AppColors.subtle,
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: _kSectionGap),
                        PlanTabSelector(
                          titles: [for (final p in plans) p.title],
                          selectedIndex: index,
                          currentIndex: currentIndex < 0 ? null : currentIndex,
                          onSelected: (i) => setState(() => _selected = i),
                        ),
                        const SizedBox(height: _kSectionGap),
                        PlanCard(
                          plan: plan,
                          isCurrent: isCurrent,
                          statusLabel: current.state.label,
                          remainingDays: status?.remainingDays ?? 0,
                        ),
                        if (soonIndex != null && soonIndex != index) ...[
                          const SizedBox(height: _kSectionGap),
                          PlanSoonRow(
                            title: plans[soonIndex].title,
                            onTap: () => setState(() => _selected = soonIndex),
                          ),
                        ],
                        if (isCurrent &&
                            status != null &&
                            _canCancel(status)) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Center(
                            child: TextButton(
                              onPressed: store.isWorking
                                  ? null
                                  : () => _cancel(store),
                              child: const Text('Cancel subscription'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
          PlanActionBar(
            label: checkoutOpen
                ? (isCurrent ? 'Current plan' : 'Subscribe')
                : 'Coming soon',
            isLoading: store.isWorking,
            onPressed: checkoutOpen && plan != null && !isCurrent
                ? () => _subscribe(store, plan)
                : null,
            footnote: checkoutOpen
                ? null
                : 'Plans open soon. We’ll notify you.',
          ),
        ],
      ),
    );
  }

  /// Index of the plan shown as a "coming soon" row while checkout is closed.
  int? _soonIndex(List<PricingPlan> plans) {
    final i = plans.indexWhere((p) => p.title == _kSoonPlan);
    return i < 0 ? null : i;
  }

  bool _canCancel(SubscriptionStatus status) =>
      !status.isCancelled && status.remainingDays > 0;
}
