import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/json/employer/employer_pricing_json.dart';
import 'package:second_careers/models/employer/applicant.dart';
import 'package:second_careers/models/employer/applicant_detail.dart';
import 'package:second_careers/models/employer/employer_checkout_quote.dart';
import 'package:second_careers/models/employer/employer_currency.dart';
import 'package:second_careers/models/employer/employer_plan_action.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/models/employer/free_plan_mask.dart';
import 'package:second_careers/models/employer/team_access.dart';

EmployerPricingJson _pricing() {
  final raw = File('assets/json/employer/pricing.json').readAsStringSync();
  return EmployerPricingJson.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

EmployerPlanAction _action(EmployerPlanStatus status, String title) {
  final titles = _pricing().planTitles;
  return EmployerPlanAction.forPlan(status: status, planTitle: title, planTitles: titles, currentPlan: status.displayPlan);
}

void main() {
  group('pricing model', () {
    test('the year end offer and unlimited copy are gone', () {
      final raw = File('assets/json/employer/pricing.json').readAsStringSync().toLowerCase();
      expect(raw, isNot(contains('year_end')));
      expect(raw, isNot(contains('unlimited')));
      expect(raw, isNot(contains('now 2')));
    });

    test('postings are Express 1, Premium 6, Platinum 12', () {
      final data = _pricing();
      String first(String plan) => data.planFor(plan, EmployerCurrency.inr)!.features.first.title;
      expect(first('Express'), 'Job postings: 1');
      expect(first('Premium'), 'Job postings: 6');
      expect(first('Platinum'), 'Job postings: 12');
    });

    test('the Free card is India only and has the web rows', () {
      final data = _pricing();
      expect(data.visibleFor(EmployerCurrency.usd).planFor('Free', EmployerCurrency.usd), isNull);
      final free = data.visibleFor(EmployerCurrency.inr).planFor('Free', EmployerCurrency.inr)!;
      expect(free.isIndiaOnly, isTrue);
      final titles = free.features.map((f) => f.title);
      expect(titles, containsAll(['Job postings: 1', '1 user', 'Jobs stay open for 365 days']));
      expect(free.features.last.title, 'If you wish to view full candidate details');
      expect(free.features.last.note, 'Upgrade to Express plan');
    });
  });

  group('price selection', () {
    test('Express shows 40,000 to a Free user and 30,000 to everyone else', () {
      final data = _pricing();
      expect(data.planFor('Express', EmployerCurrency.inr)!.priceFor(EmployerCurrency.inr), '₹30,000');
      expect(data.planFor('Express', EmployerCurrency.inr, fromFree: true)!.priceFor(EmployerCurrency.inr), '₹40,000');
      expect(data.planFor('Premium', EmployerCurrency.inr, fromFree: true)!.priceFor(EmployerCurrency.inr), '₹50,000');
    });

    test('the Free to Express base is 40,000 INR and the USD base stays 1,000', () {
      final data = _pricing();
      final inr = data.rulesFor('Express', EmployerCurrency.inr, fromFree: true)!;
      expect(inr.baseAmount, 40000);
      expect(EmployerCheckoutQuote.compute(inr, years: 1, assistedJobs: 0).total, 40000 * 1.18);
      expect(data.rulesFor('Express', EmployerCurrency.inr)!.baseAmount, 30000);
      expect(data.rulesFor('Express', EmployerCurrency.usd, fromFree: true)!.baseAmount, 1000);
      expect(data.rulesFor('Premium', EmployerCurrency.inr, fromFree: true)!.baseAmount, 50000);
    });
  });

  group('Free plan card action', () {
    test('Get Free Trial is enabled until the trial has started', () {
      const fresh = EmployerPlanStatus(country: 'India', plan: 'Premium', paymentStatus: 'expired');
      expect(_action(fresh, 'Free').label, 'Get Free Trial');
      expect(_action(fresh, 'Free').isEnabled, isTrue);
      const started = EmployerPlanStatus(country: 'India', isTrialStarted: true);
      expect(_action(started, 'Free').isEnabled, isFalse);
    });

    test('the Free card is current while a free plan is active with days left', () {
      const free = EmployerPlanStatus(country: 'India', plan: 'free', paymentStatus: 'active', remainingDays: 365, isTrialStarted: true);
      expect(free.displayPlan, 'Free');
      expect(_action(free, 'Free').isCurrent, isTrue);
      expect(_action(free, 'Express').isEnabled, isTrue);
      expect(_action(free.copyWith(), 'Free').isCurrent, isTrue);
      const lapsed = EmployerPlanStatus(country: 'India', plan: 'free', paymentStatus: 'active', remainingDays: 0);
      expect(_action(lapsed, 'Free').isCurrent, isFalse);
    });

    test('upgrading from Free is recognised whatever the plan name case', () {
      const free = EmployerPlanStatus(plan: 'free', paymentStatus: 'active', remainingDays: 365);
      expect(isEmployerUpgrade(status: free, planTitle: 'Express', planTitles: _pricing().planTitles, currentPlan: free.displayPlan), isTrue);
    });
  });

  group('masking', () {
    test('free plan detection matches the pricing category', () {
      expect(isFreePricingPlan('free'), isTrue);
      expect(isFreePricingPlan('Free'), isTrue);
      expect(isFreePricingPlan('Premium'), isFalse);
      expect(isFreePricingPlan(null), isFalse);
    });

    test('a masked applicant row carries none of the real values', () {
      const real = Applicant(
        professionalId: '1', firstName: 'Priya', lastName: 'Nair', jobTitle: 'CFO', city: 'Pune', profileImage: 'img.png');
      final m = real.masked();
      expect(m.fullName, 'Candidate Name');
      expect(m.jobTitle, 'Job Title');
      expect(m.city, 'City Name');
      expect(m.profileImage, isEmpty);
      expect('${m.fullName}${m.jobTitle}${m.city}', isNot(anyOf(contains('Priya'), contains('Pune'), contains('CFO'))));
    });

    test('a masked detail hides identity, contact and document paths', () {
      const real = ApplicantDetail(
        professionalId: '1', jobId: '2', firstName: 'Priya', lastName: 'Nair', email: 'priya@real.com',
        phone: '+91 9876543210', city: 'Pune', resumeName: 'priya_cv.pdf', resumePath: 'professional/resume/priya_cv.pdf',
        coverLetterName: 'letter.pdf', coverLetterPath: 'professional/cover-letter/letter.pdf');
      final m = real.masked();
      expect(m.fullName, 'Candidate Name');
      expect(m.email, 'candidate@example.com');
      expect(m.phone, '+00 0000000000');
      expect(m.city, 'City Name');
      expect(m.resumePath, isEmpty);
      expect(m.coverLetterPath, isEmpty);
      expect(m.resumeName, isNot(contains('priya')));
    });

    test('a detail without documents stays without documents', () {
      const real = ApplicantDetail(professionalId: '1', jobId: '2', firstName: 'A', lastName: 'B');
      expect(real.masked().resumeName, isEmpty);
    });
  });

  group('free plan gates', () {
    test('a Free employer cannot add users', () {
      const viewer = TeamViewer(userRole: 'employer', email: 'a@b.c', pricingCategory: 'free');
      expect(viewer.canAddUsers(1), isFalse);
      expect(viewer.canAddUsers(0), isFalse);
      expect(viewer.isPlanFull(1), isTrue);
    });
  });
}
