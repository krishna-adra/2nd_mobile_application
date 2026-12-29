import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/home_job_action.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/models/employer/home_post_gate.dart';

PostJobGate gate({
  String plan = 'Premium',
  String payment = 'Active',
  String role = 'employer',
  int jobsLeft = 3,
  int? days = 100,
}) =>
    postJobGate(pricingCategory: plan, paymentStatus: payment, userRole: role, jobsLeft: jobsLeft, remainingDays: days);

void main() {
  group('postJobGate', () {
    test('a live plan with posts left can post', () {
      expect(gate(), PostJobGate.allowed);
    });

    test('a free plan with days and posts left can post', () {
      expect(gate(plan: 'Free', payment: 'active', days: 365, jobsLeft: 1), PostJobGate.allowed);
    });

    test('a free plan must upgrade when expired or out of posts', () {
      expect(gate(plan: 'Free', days: 0, jobsLeft: 1), PostJobGate.upgrade);
      expect(gate(plan: 'Free', days: 300, jobsLeft: 0), PostJobGate.upgrade);
    });

    test('a recruiter on an expired Basic plan is sent to the admin', () {
      expect(gate(plan: 'Basic', role: 'recruiter', days: 0), PostJobGate.contactAdmin);
    });

    test('Basic keeps posting while it has posts, even with no days left', () {
      expect(gate(plan: 'Basic', days: 0), PostJobGate.allowed);
    });

    test('beta, unpaid and trialing plans must upgrade', () {
      expect(gate(plan: 'Beta'), PostJobGate.upgrade);
      expect(gate(payment: 'unpaid'), PostJobGate.upgrade);
      expect(gate(payment: 'trialing'), PostJobGate.upgrade);
    });

    test('a lapsed Premium plan must upgrade', () {
      expect(gate(days: 0), PostJobGate.upgrade);
    });

    test('a live plan with no posts left offers more', () {
      expect(gate(jobsLeft: 0), PostJobGate.noPostsLeft);
    });

    test('a recruiter with no posts left is sent to the admin', () {
      expect(gate(jobsLeft: 0, role: 'recruiter'), PostJobGate.contactAdmin);
    });

    test('a plan with no known tier must upgrade', () {
      expect(gate(plan: ''), PostJobGate.upgrade);
    });

    test('unknown remaining days count as a running plan', () {
      expect(gate(days: null), PostJobGate.allowed);
    });
  });

  group('canAssignJobs', () {
    test('only Premium and Platinum can assign', () {
      expect(canAssignJobs('Premium'), isTrue);
      expect(canAssignJobs('platinum'), isTrue);
      expect(canAssignJobs('Basic'), isFalse);
    });
  });

  group('homeJobActions', () {
    List<HomeJobAction> actions(HomeJobStatus status, {String role = 'employer', String plan = 'Premium'}) =>
        homeJobActions(status: status, userRole: role, pricingCategory: plan).map((e) => e.action).toList();

    test('an open job can be viewed, edited and assigned', () {
      expect(actions(HomeJobStatus.opened), [HomeJobAction.view, HomeJobAction.edit, HomeJobAction.assign]);
    });

    test('a paused job cannot be assigned', () {
      expect(actions(HomeJobStatus.paused), [HomeJobAction.view, HomeJobAction.edit]);
    });

    test('a closed job is deleted instead of edited', () {
      expect(actions(HomeJobStatus.closed), [HomeJobAction.view, HomeJobAction.delete]);
    });

    test('a recruiter never sees assign', () {
      expect(actions(HomeJobStatus.opened, role: 'recruiter'), [HomeJobAction.view, HomeJobAction.edit]);
    });

    test('assign is shown but locked below Premium', () {
      final entries = homeJobActions(status: HomeJobStatus.opened, userRole: 'employer', pricingCategory: 'Basic');
      expect(entries.last, (action: HomeJobAction.assign, isEnabled: false));
    });
  });
}
