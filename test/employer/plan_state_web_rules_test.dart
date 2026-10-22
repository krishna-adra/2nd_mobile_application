import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/common/user_summary.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/models/employer/employer_subscription.dart';

final DateTime _now = DateTime(2026, 10, 1);

EmployerSubscription _sub(
  String payment, {
  Object? days,
  String category = 'Premium',
  bool cancelled = false,
}) {
  final json = <String, dynamic>{
    'pricing_category': category,
    'payment_status': payment,
    'is_cancelled': cancelled ? 'Y' : 'N',
    'remaining_days': ?days,
  };
  return EmployerSubscription.fromSources(
    status: EmployerPlanStatus.fromJson(json),
  );
}

void main() {
  group('plan state follows payment_status like the web', () {
    test('active with negative days stays Active, with no date or days', () {
      final sub = _sub('active', days: -5);
      expect(sub.state, EmployerPlanState.active);
      expect(sub.statusLine(now: _now), 'Active');
      expect(sub.badgeLabel, 'Premium plan · Active');
    });

    test('active with zero days stays Active', () {
      expect(_sub('active', days: 0).state, EmployerPlanState.active);
    });

    test('active with missing remaining_days stays Active', () {
      final sub = _sub('active');
      expect(sub.state, EmployerPlanState.active);
      expect(sub.statusLine(now: _now), 'Active');
    });

    test('trialing is a Trial, even with days at zero', () {
      expect(
        _sub('trialing', days: 3).statusLine(now: _now),
        'Trial ends on 4 Oct 2026',
      );
      expect(_sub('trialing', days: -1).state, EmployerPlanState.trial);
    });

    test('trial_expired and expired are Expired', () {
      expect(_sub('trial_expired', days: 10).state, EmployerPlanState.expired);
      expect(_sub('expired', days: 10).state, EmployerPlanState.expired);
      expect(_sub('expired', days: -2).statusLine(now: _now), 'Expired');
    });

    test('canceled keeps its end date while days are left', () {
      final sub = _sub('canceled', days: 4);
      expect(sub.state, EmployerPlanState.cancelled);
      expect(sub.statusLine(now: _now), 'Ends on 5 Oct 2026');
      expect(_sub('canceled', days: -4).state, EmployerPlanState.cancelled);
    });

    test('account summary alone: active with negative days is Active', () {
      final summary = UserSummary.fromJson({
        'user_details': [
          {
            'pricing_category': 'Platinum',
            'payment_status': 'active',
            'remaining_days': -9,
          },
        ],
      });
      final sub = EmployerSubscription.fromSources(summary: summary);
      expect(sub.state, EmployerPlanState.active);
      expect(sub.badgeLabel, 'Platinum plan · Active');
    });

    test('no payment status and no days means no state', () {
      expect(_sub('', days: -1).state, EmployerPlanState.none);
    });
  });
}
