import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/employer/pool/employer_pool_profile_screen.dart';
import 'package:second_careers/app/employer/pool/employer_pool_routes.dart';
import 'package:second_careers/app/employer/post_job/employer_post_job_routes.dart';
import 'package:second_careers/app/employer/post_job/post_job_screen.dart';
import 'package:second_careers/components/employer/applicants/invite_schedule_choice.dart';
import 'package:second_careers/components/employer/home/home_detail_action_bar.dart';
import 'package:second_careers/components/employer/pool/pool_skill_chip.dart';
import 'package:second_careers/components/employer/post_job/post_static_chip.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/models/employer/interview_message.dart';
import 'package:second_careers/utils/form_error_feedback.dart';
import 'package:second_careers/validate/common/validators.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('required-email messages', () {
    test('forgot and reset password do not show the raw field key', () {
      expect(validateForgotPassword(email: '')['email_id'], 'Email address is required');
      expect(validateResetPassword(email: '', password: 'Strong@123', confirm: 'Strong@123')['email_id'], 'Email address is required');
    });
  });

  group('route arguments', () {
    test('the pool profile opens from a bare professional id (Best fit, Invited)', () {
      final page = buildEmployerPoolRoute(const RouteSettings(name: EmployerRoutes.poolProfile, arguments: '2C-PR-900117'));
      expect(page, isA<EmployerPoolProfileScreen>());
      expect((page! as EmployerPoolProfileScreen).summary.professionalId, '2C-PR-900117');
    });

    test('an empty id still falls through to the not-found page', () {
      expect(buildEmployerPoolRoute(const RouteSettings(name: EmployerRoutes.poolProfile, arguments: '')), isNull);
    });

    test('the post-a-job form edits the job whose id is passed (Edit job post)', () {
      final page = buildEmployerPostJobRoute(const RouteSettings(name: EmployerRoutes.postJob, arguments: '301'));
      expect((page! as PostJobScreen).editJobId, '301');
    });
  });

  group('layout', () {
    testWidgets('read-only chips hug their text inside a Wrap', (tester) async {
      await tester.pumpWidget(_host(const Wrap(children: [PostStaticChip(label: 'Budgeting'), PoolSkillChip(label: 'Treasury')])));
      expect(tester.getSize(find.byType(PostStaticChip)).width, lessThan(200));
      expect(tester.getSize(find.byType(PoolSkillChip)).width, lessThan(200));
    });

    testWidgets('the interview schedule options lay out inside a scrolling form', (tester) async {
      await tester.pumpWidget(_host(ListView(children: [InviteScheduleChoice(selected: InviteSchedule.link, onChanged: (_) {})])));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(InviteScheduleChoice)).height, lessThan(300));
    });

    testWidgets('View applicants spans the width of the job details action bar', (tester) async {
      await tester.pumpWidget(
        _host(HomeDetailActionBar(status: HomeJobStatus.opened, onViewApplicants: () {}, onEdit: () {}, onClose: () {}, onDelete: () {})),
      );
      final button = tester.getSize(find.widgetWithText(TextButton, 'View applicants'));
      expect(button.width, greaterThan(300));
    });
  });

  group('showFormErrors', () {
    testWidgets('toasts and scrolls the form back to where the errors are', (tester) async {
      final controller = ScrollController();
      late BuildContext inner;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                inner = context;
                return ListView(controller: controller, children: const [SizedBox(height: 3000)]);
              },
            ),
          ),
        ),
      );
      controller.jumpTo(1500);
      showFormErrors(inner, controller);
      await tester.pumpAndSettle();
      expect(find.text(kFormErrorsMessage), findsOneWidget);
      expect(controller.offset, 0);
      showFormErrors(inner, controller, errorsAtEnd: true);
      await tester.pumpAndSettle();
      expect(controller.offset, controller.position.maxScrollExtent);
    });
  });
}
