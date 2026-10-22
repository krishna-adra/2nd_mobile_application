import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/app/common/role_routes.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/models/common/session.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/models/employer/employer_plan.dart';

Session _session({String role = 'employer', String payment = 'Active', String category = 'Premium'}) =>
    Session(email: 'a@example.test', role: role, registrationStatus: '', paymentStatus: payment, pricingCategory: category);

void main() {
  group('employerNeedsUpgrade', () {
    test('no plan and unpaid needs an upgrade', () {
      expect(employerNeedsUpgrade(paymentStatus: 'unpaid', pricingCategory: ''), isTrue);
    });

    test('a lapsed paid plan needs an upgrade', () {
      expect(employerNeedsUpgrade(paymentStatus: 'Trial_Expired', pricingCategory: 'Premium'), isTrue);
      expect(employerNeedsUpgrade(paymentStatus: 'cancelled', pricingCategory: 'Basic'), isTrue);
    });

    test('an active plan does not', () {
      expect(employerNeedsUpgrade(paymentStatus: 'Active', pricingCategory: 'Premium'), isFalse);
    });
  });

  test('payment gate matches the web header rule', () {
    expect(isEmployerPaymentIncomplete('trialing'), isTrue);
    expect(isEmployerPaymentIncomplete('Active'), isFalse);
  });

  group('landingRoute', () {
    test('an employer lands on the employer home', () => expect(landingRoute(_session()), EmployerRoutes.home));

    test('a professional lands on the professional home', () {
      expect(landingRoute(_session(role: 'professional')), AppRoutes.home);
    });

    test('an employer with a lapsed plan goes to pricing before the wanted page', () {
      expect(landingRoute(_session(payment: 'expired'), wanted: EmployerRoutes.poolProfile), EmployerRoutes.pricing);
    });

    test('the wanted page is kept when it suits the role', () {
      expect(landingRoute(_session(), wanted: EmployerRoutes.notifications), EmployerRoutes.notifications);
      expect(landingRoute(_session(role: 'professional'), wanted: AppRoutes.notifications), AppRoutes.notifications);
    });

    test('a wanted page of the other role is ignored', () {
      expect(landingRoute(_session(), wanted: AppRoutes.home), EmployerRoutes.home);
      expect(landingRoute(_session(role: 'professional'), wanted: EmployerRoutes.poolProfile), AppRoutes.home);
    });
  });

  test('roles of routes', () {
    expect(roleOfRoute(EmployerRoutes.poolProfile), UserRole.employer);
    expect(roleOfRoute(AppRoutes.home), UserRole.professional);
    expect(roleOfRoute(AppRoutes.login), isNull);
  });

  test('employer signup resumes at account details after the first step', () {
    expect(EmployerRoutes.signupRouteAfter('new_user_signup'), EmployerRoutes.signupDetails);
    expect(EmployerRoutes.signupRouteAfter('employer_account_details'), isNull);
  });
}
