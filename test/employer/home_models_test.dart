import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/employer_role_label.dart';
import 'package:second_careers/models/employer/home_dashboard.dart';
import 'package:second_careers/models/employer/home_job.dart';
import 'package:second_careers/models/employer/home_job_assignee.dart';
import 'package:second_careers/models/employer/home_job_detail.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/models/employer/org_initials.dart';

void main() {
  group('HomeDashboard', () {
    final data = {
      'jobs_left': 3,
      'total_jobs': 5,
      'assisted_jobs': 1,
      'assisted_jobs_left': 1,
      'job_list': [
        {
          'job_id': 101,
          'job_title': 'Chief Financial Officer',
          'posted_on': 'Tue, 13 Oct 2026',
          'view_count': 142,
          'applied_count': '18',
          'assigned_user_name': 'Priya Nair',
          'employer_id': 'u-priya',
          'recruiters': [
            {'sub_user_id': 'u-priya', 'first_name': 'Priya', 'full_name': 'Nair', 'role_name': 'OWNER'},
          ],
        },
      ],
    };

    test('reads the job cards and the allowances', () {
      final dashboard = HomeDashboard.fromJson(data, status: HomeJobStatus.opened);
      final job = dashboard.jobs.single;
      expect(job.id, '101');
      expect(job.title, 'Chief Financial Officer');
      expect(job.viewCount, 142);
      expect(job.appliedCount, 18);
      expect(job.notReviewedCount, 0);
      expect(job.assignedUserName, 'Priya Nair');
      expect(job.status, HomeJobStatus.opened);
      expect(dashboard.assistedSearchLabel, '1/1');
      expect(dashboard.remainingPostsLabel, '3/5');
    });

    test('an unlimited plan reads "Unlimited"', () {
      final dashboard = HomeDashboard.fromJson({...data, 'is_unlimited_jobs': true}, status: HomeJobStatus.opened);
      expect(dashboard.remainingPostsLabel, 'Unlimited');
    });

    test('survives a missing payload', () {
      final dashboard = HomeDashboard.fromJson(null, status: HomeJobStatus.paused);
      expect(dashboard.jobs, isEmpty);
      expect(dashboard.remainingPostsLabel, '0/0');
    });

    test('a job_status on the entry wins over the filter', () {
      final job = HomeJob.fromJson({'job_id': 1, 'job_status': 'closed'}, status: HomeJobStatus.opened);
      expect(job.status, HomeJobStatus.closed);
    });
  });

  group('HomeJobAssignee', () {
    test('joins first and last name and labels the role', () {
      final owner = HomeJobAssignee.fromJson({'sub_user_id': 'u1', 'first_name': 'Priya', 'full_name': 'Nair', 'role_name': 'OWNER'});
      expect(owner.name, 'Priya Nair');
      expect(owner.roleLabel, 'Owner');
      expect(owner.initials, 'PN');
      expect(HomeJobAssignee.fromJson({'role_name': 'employer_sub_admin'}).roleLabel, 'Admin');
      expect(HomeJobAssignee.fromJson({'role_name': 'recruiter'}).roleLabel, 'Recruiter');
    });

    test('falls back to last_name when full_name is empty', () {
      expect(HomeJobAssignee.fromJson({'first_name': 'Arjun', 'last_name': 'Mehta'}).name, 'Arjun Mehta');
    });
  });

  group('HomeJobDetail', () {
    test('reads a permanent hybrid post', () {
      final detail = HomeJobDetail.fromJson({
        'id': 101,
        'job_title': 'Chief Financial Officer',
        'workplace_type': 'Hybrid',
        'location': [
          {'city': 'Bengaluru', 'country': 'India'},
        ],
        'job_type': 'Permanent Full-time',
        'duration': '0-Select',
        'currency': 'INR',
        'annual_compensation': '60 - 80 lakh',
        'skills': 'Treasury, M&A,',
        'job_desc': '<p>Own finance.</p><p>Build the team.</p>',
        'required_resume': 'Y',
        'required_cover_letter': 'N',
        'receive_notification': 'Y',
        'question_list': [
          {'custom_pre_screen_ques': 'Notice period?'},
          {'custom_pre_screen_ques': ''},
        ],
      });
      expect(detail.locations, ['Bengaluru, India']);
      expect(detail.duration, isEmpty);
      expect(detail.compensation, 'INR 60 - 80 lakh');
      expect(detail.skills, ['Treasury', 'M&A']);
      expect(detail.description, 'Own finance.\nBuild the team.');
      expect(detail.requiresResume, isTrue);
      expect(detail.requiresCoverLetter, isFalse);
      expect(detail.sendsNotification, isTrue);
      expect(detail.questions, ['Notice period?']);
    });

    test('a remote contract shows its duration and no locations', () {
      final detail = HomeJobDetail.fromJson({
        'id': 102,
        'workplace_type': 'Remote',
        'location': [
          {'city': 'Pune', 'country': 'India'},
        ],
        'job_type': 'Contract',
        'duration': '6-Months',
        'is_paid': 'N',
      });
      expect(detail.locations, isEmpty);
      expect(detail.duration, '6 Months');
      expect(detail.isPaid, isFalse);
    });

    test('builds a pay range from the minimum and maximum when no annual text exists', () {
      final detail = HomeJobDetail.fromJson({'id': 1, 'currency': 'USD', 'salary_min': '90', 'salary_max': '120'});
      expect(detail.compensation, 'USD 90 - 120');
    });
  });

  group('small helpers', () {
    test('orgInitials takes the first letters of up to two words', () {
      expect(orgInitials('Northwind Labs'), 'NL');
      expect(orgInitials('acme'), 'A');
      expect(orgInitials('  '), isEmpty);
      expect(orgInitials('One Two Three'), 'OT');
    });

    test('role and plan labels', () {
      expect(employerRoleLabel('employer'), 'Owner');
      expect(employerRoleLabel('employer_sub_admin'), 'Admin');
      expect(employerRoleLabel('other'), isEmpty);
      expect(employerPlanLabel('Premium'), 'Premium plan');
      expect(employerPlanLabel('Basic'), 'Express plan');
      expect(employerPlanLabel(''), isEmpty);
    });

    test('only an open or paused job can change status', () {
      expect(HomeJobStatus.opened.canChange, isTrue);
      expect(HomeJobStatus.paused.canChange, isTrue);
      expect(HomeJobStatus.closed.canChange, isFalse);
      expect(HomeJobStatus.fromApi('paused'), HomeJobStatus.paused);
    });
  });
}
