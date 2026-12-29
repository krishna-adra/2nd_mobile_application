import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/skeleton/plan_skeleton.dart';
import '../../../components/employer/pricing/employer_cancel_button.dart';
import '../../../components/employer/pricing/employer_plan_card.dart';
import '../../../components/employer/pricing/employer_plan_dialogs.dart';
import '../../../components/employer/pricing/employer_plan_guard.dart';
import '../../../components/employer/pricing/employer_plan_row.dart';
import '../../../components/employer/pricing/employer_plan_status_banner.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../components/professional/pricing/plan_action_bar.dart';
import '../../../components/professional/pricing/plan_tab_selector.dart';
import '../../../json/employer/employer_pricing_json.dart';
import '../../../models/employer/employer_cancel_action.dart';
import '../../../models/employer/employer_plan_action.dart';
import '../../../models/employer/employer_plan_status.dart';
import '../../../models/employer/employer_subscription.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_pricing_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const double _kSectionGap = 18;
const double _kCardGap = 12;
const String _kFallbackError = 'Something went wrong. Please try again.';

/// Plan comparison and subscription (web: employer pricing-plan page). One
/// plan is shown in full at a time; the others sit below as compact rows.
class EmployerPricingScreen extends StatefulWidget {
  const EmployerPricingScreen({super.key});

  @override
  State<EmployerPricingScreen> createState() => _EmployerPricingScreenState();
}

class _EmployerPricingScreenState extends State<EmployerPricingScreen> {
  int? _selected;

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
    await context.read<EmployerPricingStore>().resetAndLoad(
      summary: users.summary,
    );
  }

  /// Pull-to-refresh: the plan status again (the screen keeps showing the old
  /// plans while it runs).
  Future<void> _handleRefresh() => context.read<EmployerPricingStore>().refresh(
    summary: context.read<UserStore>().summary,
  );

  /// Opens on the plan the employer is subscribed to, else the popular plan.
  int _initialIndex(EmployerPricingJson data, [String current = '']) {
    final own = data.planTitles.indexWhere(
      (t) => t.toLowerCase() == current.toLowerCase(),
    );
    if (current.isNotEmpty && own >= 0) return own;
    final popular = data.planTitles.indexOf(data.popularPlan);
    return popular < 0 ? 0 : popular;
  }

  EmployerPlanAction _actionFor(
    EmployerPricingJson data,
    EmployerPlanStatus status,
    String title,
    String current,
  ) => EmployerPlanAction.forPlan(
    status: status,
    planTitle: title,
    planTitles: data.planTitles,
    currentPlan: current,
  );

  /// The plan the employer is on: the checkout status (which the web merges over the account), else the account's category.
  String _currentPlan(EmployerPlanStatus status, String category) =>
      status.plan.isNotEmpty ? status.displayPlan : category;

  EmployerSubscription _subscription(EmployerPlanStatus status) =>
      EmployerSubscription.fromSources(
        summary: context.read<UserStore>().summary,
        status: status,
      );

  /// Whether [title] is the plan the employer is on and it has not lapsed.
  bool _isOwn(EmployerPlanStatus status, String title, String current) =>
      current.isNotEmpty &&
      !status.isExpired &&
      title.toLowerCase() == current.toLowerCase();

  void _handleSelected(int index) => setState(() => _selected = index);

  /// Starts the Free plan, then shows its confirmation page.
  Future<void> _subscribeFree(EmployerPricingStore store) async {
    final email = context.read<UserStore>().summary?.email ?? '';
    if (!await store.subscribeFree() || !mounted) {
      if (mounted) showToast(context, store.error ?? _kFallbackError);
      return;
    }
    unawaited(
      Navigator.pushNamed(
        context,
        EmployerRoutes.freePlanSuccess,
        arguments: store.status?.email.isNotEmpty == true
            ? store.status!.email
            : email,
      ),
    );
  }

  Future<void> _subscribe(EmployerPlanStatus status, String planTitle) async {
    if (status.hasUnusedAllowance &&
        !await confirmPlanChange(context, status)) {
      return;
    }
    if (!mounted) return;
    unawaited(
      Navigator.pushNamed(
        context,
        EmployerRoutes.checkout,
        arguments: planTitle,
      ),
    );
  }

  Future<void> _cancel(EmployerPricingStore store) async {
    if (!await confirmCancelSubscription(context) || !mounted) return;
    final users = context.read<UserStore>();
    final done = await store.cancel(
      fallbackEmail: users.summary?.email ?? '',
      summary: users.summary,
    );
    if (done) await users.refresh();
    if (!mounted) return;
    showToast(
      context,
      done ? 'Subscription cancelled.' : (store.error ?? _kFallbackError),
    );
  }

  EmployerCancelAction _cancelFor(
    EmployerPricingStore store,
    EmployerPlanStatus status,
    String title,
    String current,
  ) => EmployerCancelAction.forPlan(
    status: status,
    planTitle: title,
    currentPlan: current,
    isCancelling: store.isCancelling,
  );

  /// Footer button text: the running plan reads Current plan, a higher plan
  /// Upgrade, anything else Subscribe.
  String _ctaLabel(
    EmployerPricingJson data,
    EmployerPlanStatus status,
    EmployerPlanAction action,
    String title,
    String current,
  ) {
    if (action.isCurrent) return 'Current plan';
    if (title == kFreePlanTitle) return action.label;
    final isUpgrade =
        action.isEnabled &&
        isEmployerUpgrade(
          status: status,
          planTitle: title,
          planTitles: data.planTitles,
          currentPlan: current,
        );
    return isUpgrade ? 'Upgrade to $title' : 'Subscribe to $title';
  }

  /// Why a plan cannot be bought, shown under its disabled button.
  String? _footnoteFor(
    EmployerPlanAction action,
    String title,
    String current,
  ) => action.isEnabled || action.isCurrent
      ? null
      : title == kFreePlanTitle
      ? 'The free trial has already been used.'
      : 'You are on $current. Lower plans are not available while it is active.';

  Widget _content(
    EmployerPricingJson data,
    EmployerPricingStore store,
    EmployerPlanStatus status,
    String category,
  ) {
    final currency = status.currency;
    final current = _currentPlan(status, category);
    final index = _selected ?? _initialIndex(data, current);
    final plan = data.planFor(
      data.planTitles[index],
      currency,
      fromFree: status.isFreePlan,
    )!;
    final action = _actionFor(data, status, plan.title, current);
    final subscription = _subscription(status);
    final isOwn = action.isCurrent || _isOwn(status, plan.title, current);
    final band = isOwn
        ? (status.remainingDays > 0
              ? 'Current plan · ${subscription.state.label} · ${status.remainingDays} days left'
              : 'Current plan · ${subscription.state.label}')
        : plan.band;
    return AppRefresh(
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
          if (subscription.hasPlan) ...[
            EmployerPlanStatusBanner(subscription: subscription),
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
            'Post more jobs, add users and get help finding candidates.',
            style: AppText.bodyLarge.copyWith(
              color: AppColors.subtle,
              height: 1.55,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: _kSectionGap),
          PlanTabSelector(
            titles: data.planTitles,
            selectedIndex: index,
            onSelected: _handleSelected,
          ),
          const SizedBox(height: _kSectionGap),
          EmployerPlanCard(
            plan: plan,
            currency: currency,
            band: band,
            isCurrent: isOwn,
          ),
          for (final (i, title) in data.planTitles.indexed.toList().reversed)
            if (i != index) ...[
              const SizedBox(height: _kCardGap),
              EmployerPlanRow(
                plan: data.planFor(
                  title,
                  currency,
                  fromFree: status.isFreePlan,
                )!,
                currency: currency,
                isCurrent:
                    _actionFor(data, status, title, current).isCurrent ||
                    _isOwn(status, title, current),
                onTap: () => _handleSelected(i),
              ),
            ],
          const SizedBox(height: _kSectionGap),
          Text(
            currency.hasGst
                ? '* ${data.gstNote} ${data.assistedNote(currency)}'
                : data.assistedNote(currency),
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allPlans = context.watch<EmployerPricingJson?>();
    final store = context.watch<EmployerPricingStore>();
    final category = context.select<UserStore, String>(
      (user) => user.summary?.pricingCategory ?? '',
    );
    final status = store.status;
    // The Free plan is for India only.
    final data = allPlans != null && status != null
        ? allPlans.visibleFor(status.currency)
        : allPlans;
    final ready = data != null && data.plans.isNotEmpty && status != null;
    final normalisedCategory = category == 'Basic' ? 'Express' : category;
    final current = ready ? _currentPlan(status, normalisedCategory) : '';
    final index = ready ? (_selected ?? _initialIndex(data, current)) : 0;
    final selectedAction = ready
        ? _actionFor(data, status, data.planTitles[index], current)
        : null;
    final selectedCancel = ready
        ? _cancelFor(store, status, data.planTitles[index], current)
        : EmployerCancelAction.hidden;
    return EmployerPlanGuard(
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Column(
          children: [
            const SubPageHeader(title: 'Pricing plan'),
            Expanded(
              child: LoadStateView(
                loadingView: const PlanSkeleton(),
                isLoading:
                    data == null ||
                    store.isLoading ||
                    (status == null && store.error == null),
                hasData: ready,
                error: store.error,
                onRetry: _handleRefresh,
                onRefresh: _handleRefresh,
                emptyTitle: 'No plans available',
                emptyMessage: 'Check back soon.',
                builder: (_) =>
                    _content(data!, store, status!, normalisedCategory),
              ),
            ),
            if (ready && selectedAction != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: PlanActionBar(
                  label: _ctaLabel(
                    data,
                    status,
                    selectedAction,
                    data.planTitles[index],
                    current,
                  ),
                  onPressed: selectedAction.isEnabled
                      ? () => data.planTitles[index] == kFreePlanTitle
                            ? _subscribeFree(store)
                            : _subscribe(status, data.planTitles[index])
                      : null,
                  isLoading:
                      store.isSubscribingFree &&
                      data.planTitles[index] == kFreePlanTitle,
                  footnote: _footnoteFor(
                    selectedAction,
                    data.planTitles[index],
                    current,
                  ),
                  secondary: selectedCancel.isVisible
                      ? EmployerCancelButton(
                          action: selectedCancel,
                          onPressed: () => _cancel(store),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
