import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/professional/jobs/job_detail_screen.dart';
import 'package:second_careers/components/professional/jobs/job_detail_actions.dart';
import 'package:second_careers/models/professional/job.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/services/professional/resume_apply_service.dart';
import 'package:second_careers/store/professional/job_detail_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';

import '../support/recording_client.dart';

const String _why = 'Why is this job recommended?';
const String _hintPath = '/get_recommended_job_hint';
const String _savePath = '/professional_job_save';

Map<String, dynamic> _ok(Object data, {String message = ''}) => {'error_code': 0, 'message': message, 'data': data};

class _Harness {
  _Harness({String by = '', String notes = '', String hint = 'AI says fit', String saveMessage = 'Job saved successfully'}) {
    backend = RecordingBackend(
      replies: {
        '/selected_job_details': (_) => _ok([
              {
                'id': 7,
                'job_id': 7,
                'job_title': 'Head of Sales',
                'company_name': 'Bharat',
                'pricing_category': 'Gold',
                'company_description': 'We sell things',
                'saved_status': 'unsaved',
                'recommended_by': by,
                'sc_recommended_notes': notes,
                'feedback_collected': 'Y',
              },
            ]),
        _hintPath: (_) => _ok({'result': hint}),
        _savePath: (_) => _ok({}, message: saveMessage),
      },
    );
    final service = JobsService(backend.api);
    lists = JobsStore(service);
    detail = JobDetailStore(service, lists);
  }

  late final RecordingBackend backend;
  late final JobsStore lists;
  late final JobDetailStore detail;

  Widget app({JobsTab? source, Job? seed}) => MultiProvider(
        providers: [
          ChangeNotifierProvider<JobsStore>.value(value: lists),
          ChangeNotifierProvider<JobDetailStore>.value(value: detail),
          Provider<ResumeApplyService>.value(value: ResumeApplyService(backend.api)),
        ],
        child: MaterialApp(home: JobDetailScreen(jobId: 7, source: source, seed: seed)),
      );
}

Future<void> _open(WidgetTester tester, _Harness h, {JobsTab? source, Job? seed}) async {
  tester.view.physicalSize = const Size(375, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(h.app(source: source, seed: seed));
  await tester.pumpAndSettle();
}

Finder _inside(String key, Type type) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(type));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('why recommended visibility', () {
    for (final source in [JobsTab.all, JobsTab.applied, JobsTab.saved, null]) {
      testWidgets('source $source: no section and no hint request', (tester) async {
        final h = _Harness(by: 'AI Recommendation', notes: 'Strong match');
        const seed = Job(id: 7, feedbackJobId: 7, recommendedBy: 'AI Recommendation', recommendedNotes: 'Strong match');
        await _open(tester, h, source: source, seed: seed);
        expect(find.text(_why), findsNothing);
        expect(find.text('Strong match'), findsNothing);
        expect(h.backend.to(_hintPath), isEmpty);
      });
    }

    testWidgets('Recommended with notes shows the section and the text', (tester) async {
      final h = _Harness(by: '2nd Career Recommendation', notes: 'Fits your sales background');
      await _open(tester, h, source: JobsTab.recommended);
      expect(find.text(_why), findsOneWidget);
      expect(find.text('Fits your sales background'), findsOneWidget);
      expect(h.backend.to(_hintPath), isEmpty);
    });

    for (final notes in ['', '   ', 'nan', 'null']) {
      testWidgets('Recommended with notes "$notes" hides the whole section', (tester) async {
        final h = _Harness(by: '2nd Career Recommendation', notes: notes);
        await _open(tester, h, source: JobsTab.recommended);
        expect(find.text(_why), findsNothing);
      });
    }

    testWidgets('Recommended AI shows the fetched hint after one request', (tester) async {
      final h = _Harness(by: 'AI Recommendation');
      await _open(tester, h, source: JobsTab.recommended);
      expect(find.text(_why), findsOneWidget);
      expect(find.text('AI says fit'), findsOneWidget);
      expect(h.backend.to(_hintPath), hasLength(1));
    });

    testWidgets('Recommended AI with an empty hint hides the section', (tester) async {
      final h = _Harness(by: 'AI Recommendation', hint: ' ');
      await _open(tester, h, source: JobsTab.recommended);
      expect(find.text(_why), findsNothing);
    });
  });

  group('layout', () {
    testWidgets('About is the first card under the header', (tester) async {
      final h = _Harness(by: '2nd Career Recommendation', notes: 'Fits you');
      await _open(tester, h, source: JobsTab.recommended);
      final about = tester.getTopLeft(find.text('About Bharat')).dy;
      final why = tester.getTopLeft(find.text(_why)).dy;
      expect(about, lessThan(why));
    });

    testWidgets('bottom bar: 50/50 buttons, 12px gap, 52px high', (tester) async {
      final h = _Harness(by: '2nd Career Recommendation', notes: 'Fits you');
      await _open(tester, h, source: JobsTab.recommended);
      Rect r(String key) => tester.getRect(find.byKey(Key(key)));
      final apply = r('job-detail-apply');
      final dismiss = r('job-detail-not-interested');
      final save = r('job-detail-save');
      final share = r('job-detail-share');
      expect(apply.width, closeTo(dismiss.width, 0.5));
      expect(dismiss.left - apply.right, closeTo(12, 0.5));
      expect(save.width, closeTo(share.width, 0.5));
      expect(share.width, closeTo(apply.width, 0.5));
      for (final b in [apply, dismiss, save, share]) {
        expect(b.height, greaterThanOrEqualTo(52));
      }
      expect(find.text('Share job'), findsOneWidget);
    });

    testWidgets('Not interested is only offered from Recommended', (tester) async {
      final h = _Harness();
      await _open(tester, h, source: JobsTab.all);
      expect(find.byKey(const Key('job-detail-not-interested')), findsNothing);
      expect(find.byKey(const Key('job-detail-save')), findsOneWidget);
    });
  });

  group('save', () {
    testWidgets('one request, then Saved with the backend message', (tester) async {
      final h = _Harness();
      await _open(tester, h, source: JobsTab.all);
      await tester.tap(find.byKey(const Key('job-detail-save')));
      await tester.pumpAndSettle();
      expect(h.backend.to(_savePath), hasLength(1));
      expect(h.backend.to(_savePath).single.json, {'job_id': 7});
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Job saved successfully'), findsOneWidget);
      expect(tester.widget<TextButton>(_inside('job-detail-save', TextButton)).onPressed, isNull);
    });

    test('store: busy while the request runs, a second call sends nothing', () async {
      final h = _Harness();
      const job = Job(id: 7, feedbackJobId: 7, pricingCategory: 'Gold');
      final first = h.detail.save(job);
      expect(h.detail.isSaving(7), isTrue);
      final second = await h.detail.save(job);
      final result = await first;
      expect(second.ok, isFalse);
      expect(result.message, 'Job saved successfully');
      expect(h.detail.isSaving(7), isFalse);
      expect(h.backend.to(_savePath), hasLength(1));
    });

    testWidgets('bar shows a spinner and disables Save while saving', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: JobDetailActions(
              job: const Job(id: 1, feedbackJobId: 1, pricingCategory: 'Gold'),
              isApplying: false,
              isSaving: true,
              onApply: () {},
              onNotInterested: () {},
              onSave: () {},
              onShare: () {},
            ),
          ),
        ),
      );
      expect(_inside('job-detail-save', CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<TextButton>(_inside('job-detail-save', TextButton)).onPressed, isNull);
    });
  });
}
