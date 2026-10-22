import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/jobs/job_detail_actions.dart';
import 'package:second_careers/models/professional/job.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/store/professional/job_detail_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';

import '../support/recording_client.dart';

Map<String, dynamic> _job(int id, {String applied = ''}) => {
  'id': id,
  'job_title': 'Job $id',
  'pricing_category': 'Gold',
  'applied_status': applied,
  'total_count': 1,
};

Map<String, dynamic> _ok(Object data) => {'error_code': 0, 'data': data};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecordingBackend backend;
  late JobsStore lists;
  late JobDetailStore detail;
  var applied = <Map<String, dynamic>>[];
  var applyReply = <String, dynamic>{'error_code': 0, 'message': 'Applied!'};

  setUp(() {
    applied = [];
    applyReply = {'error_code': 0, 'message': 'Applied!'};
    backend = RecordingBackend(
      replies: {
        '/professional_applied_jobs': (_) => _ok([for (final j in applied) j]),
        '/professional_dashboard': (_) => _ok({
          'job_details': [_job(1), _job(2, applied: 'applied')],
          'total_count': 2,
        }),
        '/selected_job_details': (_) => _ok([_job(1)]),
        '/professional_job_apply': (_) => applyReply,
      },
    );
    final service = JobsService(backend.api);
    lists = JobsStore(service);
    detail = JobDetailStore(service, lists);
  });

  test('jobs applied from the API open as Applied', () async {
    await lists.load(JobsTab.all);
    expect(lists.listOf(JobsTab.all).jobs.map((j) => j.isApplied), [
      false,
      true,
    ]);
  });

  test(
    'apply sends the web multipart fields and updates list and detail',
    () async {
      await lists.load(JobsTab.all);
      await lists.load(JobsTab.applied);
      await detail.load(1);
      final job = lists.listOf(JobsTab.all).jobs.first;

      final result = await detail.apply(job);

      expect(result.ok, isTrue);
      expect(result.message, 'Applied!');
      final r = backend.to('/professional_job_apply').single;
      expect(r.fields['job_id'], '1');
      expect(r.fields['status_questions_list'], 'null');
      expect(detail.job(1)!.isApplied, isTrue);
      expect(lists.listOf(JobsTab.all).jobs.first.isApplied, isTrue);
    },
  );

  test(
    'the Applied tab refetches on its next visit and a re-fetch keeps Applied',
    () async {
      await lists.load(JobsTab.all);
      await lists.load(JobsTab.applied);
      await detail.load(1);
      await detail.apply(lists.listOf(JobsTab.all).jobs.first);

      applied = [_job(1, applied: 'applied')];
      final before = backend.to('/professional_applied_jobs').length;
      await lists.load(JobsTab.applied);
      expect(backend.to('/professional_applied_jobs').length, before + 1);
      expect(lists.listOf(JobsTab.applied).jobs.map((j) => j.id), [1]);

      await detail.refresh(1);
      expect(detail.job(1)!.isApplied, isTrue);
      await lists.refresh(JobsTab.all);
      expect(lists.listOf(JobsTab.all).jobs.first.isApplied, isTrue);
    },
  );

  test(
    'an apply error keeps the Apply state and returns the message',
    () async {
      applyReply = {'error_code': 1, 'message': 'Profile incomplete'};
      await lists.load(JobsTab.all);
      final result = await detail.apply(lists.listOf(JobsTab.all).jobs.first);

      expect(result.ok, isFalse);
      expect(result.message, 'Profile incomplete');
      expect(lists.listOf(JobsTab.all).jobs.first.isApplied, isFalse);
      expect(detail.isApplying(1), isFalse);
    },
  );

  test('a second tap while applying sends nothing', () async {
    await lists.load(JobsTab.all);
    final job = lists.listOf(JobsTab.all).jobs.first;
    final first = detail.apply(job);
    final second = await detail.apply(job);
    await first;

    expect(second.ok, isFalse);
    expect(backend.to('/professional_job_apply'), hasLength(1));
  });

  testWidgets('detail button reads Applied with a check and is disabled', (
    tester,
  ) async {
    Widget bar(Job job) => MaterialApp(
      home: Scaffold(
        body: JobDetailActions(
          job: job,
          isApplying: false,
          onApply: () {},
          onNotInterested: () {},
        ),
      ),
    );
    await tester.pumpWidget(
      bar(const Job(id: 1, feedbackJobId: 1, title: 'A')),
    );
    expect(find.text('Apply now'), findsOneWidget);

    await tester.pumpWidget(
      bar(
        const Job(
          id: 1,
          feedbackJobId: 1,
          title: 'A',
          appliedStatus: 'applied',
        ),
      ),
    );
    expect(find.text('Applied'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
  });
}
