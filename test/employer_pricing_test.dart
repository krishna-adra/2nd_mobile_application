import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/json/employer/employer_pricing_json.dart';
import 'package:second_careers/models/employer/employer_checkout_quote.dart';
import 'package:second_careers/models/employer/employer_currency.dart';
import 'package:second_careers/models/employer/employer_plan_action.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';

const List<String> _titles = ['Express', 'Premium', 'Platinum'];

EmployerPricingJson _pricing() {
  final raw = File('assets/json/employer/pricing.json').readAsStringSync();
  return EmployerPricingJson.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

EmployerPlanStatus _status({
  String plan = 'Premium',
  String payment = 'active',
  int days = 42,
  bool cancelled = false,
  String country = 'India',
}) =>
    EmployerPlanStatus(country: country, plan: plan, paymentStatus: payment, remainingDays: days, isCancelled: cancelled);

EmployerPlanAction _action(EmployerPlanStatus status, String title) =>
    EmployerPlanAction.forPlan(status: status, planTitle: title, planTitles: _titles, currentPlan: status.displayPlan);

void main() {
  group('EmployerCurrency', () {
    test('India pays in rupees with Indian digit grouping, others in dollars', () {
      expect(EmployerCurrency.forCountry('India'), EmployerCurrency.inr);
      expect(EmployerCurrency.forCountry('Canada'), EmployerCurrency.usd);
      expect(EmployerCurrency.inr.format(150000), '₹1,50,000');
      expect(EmployerCurrency.usd.format(15000), r'$15,000');
      expect(EmployerCurrency.inr.format(1485.5), '₹1,485.5');
    });
  });

  group('EmployerCheckoutQuote', () {
    final rules = _pricing().rulesFor('Premium', EmployerCurrency.inr)!;

    test('adds assisted search and GST like the web (board: 94,400)', () {
      final quote = EmployerCheckoutQuote.compute(rules, years: 1, assistedJobs: 1);
      expect(quote.planAmount, 50000);
      expect(quote.assistedAmount, 30000);
      expect(quote.gst, 14400);
      expect(quote.total, 94400);
    });

    test('a second year gets the 25% discount on the plan amount only', () {
      final quote = EmployerCheckoutQuote.compute(rules, years: 2, assistedJobs: 1);
      expect(quote.planAmount, 100000);
      expect(quote.discount, 25000);
      expect(quote.gst, closeTo(18900, 0.001));
      expect(quote.total, closeTo(123900, 0.001));
    });

    test('Express is a one time fee whatever the years', () {
      final express = _pricing().rulesFor('Express', EmployerCurrency.inr)!;
      final quote = EmployerCheckoutQuote.compute(express, years: 2, assistedJobs: 0);
      expect(quote.years, 1);
      expect(quote.total, closeTo(35400, 0.001));
    });

    test('dollar payments carry no GST', () {
      final usd = _pricing().rulesFor('Platinum', EmployerCurrency.usd)!;
      final quote = EmployerCheckoutQuote.compute(usd, years: 1, assistedJobs: 2);
      expect(quote.gst, 0);
      expect(quote.total, 15000 + 6000);
      expect(usd.assistedMax, 2);
    });
  });

  group('EmployerPricingJson', () {
    test('lists the plans in the web order with currency specific prices', () {
      final data = _pricing();
      expect(data.planTitles, ['Free', ..._titles]);
      expect(data.visibleFor(EmployerCurrency.inr).planTitles, ['Free', ..._titles]);
      expect(data.visibleFor(EmployerCurrency.usd).planTitles, _titles);
      final platinum = data.planFor('platinum', EmployerCurrency.inr)!;
      expect(platinum.priceFor(EmployerCurrency.inr), '₹1,50,000');
      expect(platinum.unitFor(EmployerCurrency.inr), '* / year');
      expect(platinum.priceFor(EmployerCurrency.usd), r'$15,000');
    });

    test('fills the assisted search price into the features', () {
      final data = _pricing();
      final inr = data.planFor('Premium', EmployerCurrency.inr)!.features.map((f) => f.title);
      final usd = data.planFor('Premium', EmployerCurrency.usd)!.features.map((f) => f.title);
      expect(inr, contains('Assisted search is optional at ₹30,000 per job'));
      expect(usd, contains(r'Assisted search is optional at $3,000 per job (limited to two jobs per year)'));
    });

    test('an unknown plan has no card and no rules', () {
      expect(_pricing().planFor('Gold', EmployerCurrency.inr), isNull);
      expect(_pricing().rulesFor('Gold', EmployerCurrency.inr), isNull);
    });
  });

  group('EmployerPlanStatus', () {
    test('picks the gateway like the web', () {
      expect(_status().gateway, 'razorpay');
      expect(_status(country: 'Canada').gateway, 'stripe');
      expect(const EmployerPlanStatus(country: 'India', paidWithStripe: true).gateway, 'stripe');
    });

    test('Basic is sold as Express', () => expect(_status(plan: 'Basic').displayPlan, 'Express'));

    test('warns about unused allowance only while the plan runs', () {
      expect(const EmployerPlanStatus(remainingDays: 5, jobsLeft: 2).hasUnusedAllowance, isTrue);
      expect(const EmployerPlanStatus(remainingDays: 0, jobsLeft: 2).hasUnusedAllowance, isFalse);
      expect(const EmployerPlanStatus(remainingDays: 5).hasUnusedAllowance, isFalse);
    });

    test('banner says what the employer is on', () {
      final now = DateTime(2026, 10, 18);
      expect(_status().bannerText(now: now), 'You’re on Premium, active until 29 Nov 2026');
      expect(_status(payment: 'expired', days: 0).bannerText(now: now), 'Your Premium plan has expired');
      expect(const EmployerPlanStatus().bannerText(now: now), isNull);
    });
  });

  group('EmployerPlanAction', () {
    test('the running plan shows Subscribed and lower plans are blocked', () {
      final status = _status();
      expect(_action(status, 'Premium').label, 'Subscribed');
      expect(_action(status, 'Premium').isCurrent, isTrue);
      expect(_action(status, 'Express').isEnabled, isFalse);
      expect(_action(status, 'Platinum').isEnabled, isTrue);
    });

    test('an expired plan can subscribe to anything', () {
      final status = _status(payment: 'expired', days: 0);
      for (final title in _titles) {
        expect(_action(status, title).isEnabled, isTrue, reason: title);
        expect(_action(status, title).isCurrent, isFalse, reason: title);
      }
    });

    test('the last seven days open every plan but keep the current one', () {
      final status = _status(days: 5);
      expect(_action(status, 'Express').isEnabled, isTrue);
      expect(_action(status, 'Premium').isCurrent, isTrue);
    });

    test('a cancelled plan stays current and others can be bought', () {
      final status = _status(payment: 'cancelled', cancelled: true);
      expect(_action(status, 'Premium').isCurrent, isTrue);
      expect(_action(status, 'Express').isEnabled, isTrue);
    });
  });
}
