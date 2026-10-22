import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/pricing/plan_info_banner.dart';
import 'package:second_careers/components/professional/pricing/plan_status_chip.dart';
import 'package:second_careers/components/professional/pricing/plan_tab_selector.dart';
import 'package:second_careers/models/common/user_summary.dart';
import 'package:second_careers/models/professional/professional_plan.dart';
import 'package:second_careers/models/professional/subscription_status.dart';
import 'package:second_careers/stylesheet/app_colors.dart';

UserSummary _summary(String plan, String payment, {int? days}) => UserSummary(
  firstName: 'A',
  lastName: 'B',
  email: 'a@b.c',
  profilePercentage: 50,
  notificationCount: 0,
  pricingCategory: plan,
  paymentStatus: payment,
  remainingDays: days,
);

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  // Web pricing_card: is_plan_expired = /expired|unpaid|beta|trial_expired/,
  // is_subscribed = /active|trialing/; remaining_days never decides it.
  const expected = {
    'active': ProfessionalPlanState.active,
    'trialing': ProfessionalPlanState.active,
    'cancelled': ProfessionalPlanState.cancelled,
    'expired': ProfessionalPlanState.expired,
    'unpaid': ProfessionalPlanState.expired,
    '': ProfessionalPlanState.active,
  };

  for (final plan in ['Basic', 'Premium', 'Platinum']) {
    for (final entry in expected.entries) {
      test('$plan x "${entry.key}" is ${entry.value.name}', () {
        final p = ProfessionalPlan.fromSources(
          summary: _summary(plan, entry.key, days: -3),
        );
        expect(p.name, plan);
        expect(p.state, entry.value);
        expect(p.isActive, entry.value == ProfessionalPlanState.active);
        expect(p.badgeLabel, '$plan plan · ${entry.value.label}');
      });
    }
  }

  test('Basic stays Basic and no plan gives no badge', () {
    final basic = ProfessionalPlan.fromSources(
      summary: _summary('Basic', 'active'),
    );
    expect(basic.planLabel, 'Basic plan');
    expect(basic.isPlan('basic'), isTrue);
    expect(basic.isPlan('Premium'), isFalse);
    final none = ProfessionalPlan.fromSources(summary: _summary('', 'active'));
    expect(none.hasPlan, isFalse);
    expect(none.badgeLabel, '');
  });

  test('checkout status overrides the summary', () {
    final p = ProfessionalPlan.fromSources(
      summary: _summary('Basic', 'active'),
      status: const SubscriptionStatus(
        plan: 'Premium',
        paymentStatus: 'expired',
      ),
    );
    expect(p.badgeLabel, 'Premium plan · Expired');
  });

  testWidgets('drawer and profile chip reads "Basic plan · Active"', (
    tester,
  ) async {
    final plan = ProfessionalPlan.fromSources(
      summary: _summary('Basic', 'active'),
    );
    await tester.pumpWidget(_host(PlanStatusChip(plan: plan)));
    expect(find.text('Basic plan · Active'), findsOneWidget);
  });

  testWidgets('pricing banner shows the plan with a green Active chip', (
    tester,
  ) async {
    final plan = ProfessionalPlan.fromSources(
      summary: _summary('Basic', 'trialing'),
    );
    await tester.pumpWidget(
      _host(
        PlanInfoBanner(
          message: 'You’re on the ${plan.planLabel}',
          chip: PlanStatusChip(plan: plan, label: plan.state.label),
        ),
      ),
    );
    expect(find.text('You’re on the Basic plan'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    final chip = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(PlanStatusChip),
            matching: find.byType(Container),
          )
          .first,
    );
    expect((chip.decoration! as BoxDecoration).color, AppColors.successTint);
  });

  testWidgets('current tab shows "Current plan"', (tester) async {
    await tester.pumpWidget(
      _host(
        PlanTabSelector(
          titles: const ['Basic', 'Premium', 'Platinum'],
          selectedIndex: 1,
          currentIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );
    expect(find.text('Current plan'), findsOneWidget);
  });
}
