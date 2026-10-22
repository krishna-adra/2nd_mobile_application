import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/employer/pricing/employer_plan_status_banner.dart';
import 'package:second_careers/models/common/user_summary.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/models/employer/employer_subscription.dart';

final DateTime _now = DateTime(2026, 10, 1);

EmployerPlanStatus _fixture(String name) {
  final raw = jsonDecode(File('assets/mock/employer/$name.json').readAsStringSync()) as Map<String, dynamic>;
  return EmployerPlanStatus.fromJson(raw['data'] as Map<String, dynamic>);
}

UserSummary _summary({String category = 'Basic', String payment = 'active', int? days}) => UserSummary.fromJson({
      'user_details': [
        {'first_name': 'Priya', 'pricing_category': category, 'payment_status': payment, 'remaining_days': days},
      ],
    });

void main() {
  group('EmployerSubscription', () {
    test('active plan shows the end date and what is left', () {
      final sub = EmployerSubscription.fromSources(status: _fixture('get_checkout_status'));
      expect(sub.plan, 'Premium');
      expect(sub.state, EmployerPlanState.active);
      expect(sub.statusLine(now: _now), 'Active until 12 Nov 2026');
      expect((sub.jobsLeft, sub.assistedLeft), (4, 1));
    });

    test('trialing plan is a Trial', () {
      final sub = EmployerSubscription.fromSources(status: _fixture('get_checkout_status_trial'));
      expect(sub.state, EmployerPlanState.trial);
      expect(sub.statusLine(now: _now), 'Trial ends on 13 Oct 2026');
    });

    test('expired plan reads Expired with no date', () {
      final sub = EmployerSubscription.fromSources(status: _fixture('get_checkout_status_expired'));
      expect(sub.state, EmployerPlanState.expired);
      expect(sub.statusLine(now: _now), 'Expired');
      expect(sub.isRunning, isFalse);
    });

    test('cancelled plan keeps access until the period ends', () {
      final sub = EmployerSubscription.fromSources(status: _fixture('get_checkout_status_cancelled'));
      expect(sub.state, EmployerPlanState.cancelled);
      expect(sub.statusLine(now: _now), 'Ends on 21 Oct 2026');
      expect(sub.isRunning, isTrue);
    });

    test('the account summary alone names the plan; Basic is sold as Express', () {
      final sub = EmployerSubscription.fromSources(summary: _summary());
      expect(sub.plan, 'Express');
      expect(sub.state, EmployerPlanState.active);
      expect(sub.badgeLabel, 'Express plan · Active');
    });

    test('no plan at all gives an empty badge', () {
      final sub = EmployerSubscription.fromSources(summary: _summary(category: '', payment: 'unpaid'));
      expect(sub.hasPlan, isFalse);
      expect(sub.badgeLabel, isEmpty);
    });

    test('a checkout answer without a plan name falls back to the summary', () {
      final status = EmployerPlanStatus.fromJson(const {'country': 'India', 'remaining_days': 30}).withFallback(_summary(category: 'Platinum'));
      expect(status.plan, 'Platinum');
      expect(status.paymentStatus, 'active');
      expect(EmployerSubscription.fromSources(status: status).state, EmployerPlanState.active);
    });

    test('the web answer may call the plan pricing_category', () {
      final status = EmployerPlanStatus.fromJson(const {'pricing_category': 'Premium', 'payment_status': 'active', 'remaining_days': 5});
      expect(status.plan, 'Premium');
    });
  });

  group('EmployerPlanStatusBanner', () {
    Future<void> pump(WidgetTester tester, String fixture) => tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EmployerPlanStatusBanner(subscription: EmployerSubscription.fromSources(status: _fixture(fixture)), now: _now),
            ),
          ),
        );

    testWidgets('active', (tester) async {
      await pump(tester, 'get_checkout_status');
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Active until 12 Nov 2026 · 42 days left'), findsOneWidget);
      expect(find.text('Job posts left: 4 · Assisted searches left: 1'), findsOneWidget);
    });

    testWidgets('trial', (tester) async {
      await pump(tester, 'get_checkout_status_trial');
      expect(find.text('Trial'), findsOneWidget);
      expect(find.textContaining('Trial ends on 13 Oct 2026'), findsOneWidget);
    });

    testWidgets('expired', (tester) async {
      await pump(tester, 'get_checkout_status_expired');
      expect(find.text('Expired'), findsNWidgets(2));
      expect(find.textContaining('Job posts left'), findsNothing);
    });

    testWidgets('cancelled', (tester) async {
      await pump(tester, 'get_checkout_status_cancelled');
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.textContaining('Ends on 21 Oct 2026'), findsOneWidget);
    });
  });
}
