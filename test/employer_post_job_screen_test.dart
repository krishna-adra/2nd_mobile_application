import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/app/employer/post_job/post_job_screen.dart';
import 'package:second_careers/json/employer/post_job_json.dart';
import 'package:second_careers/models/employer/job_modes.dart';
import 'package:second_careers/models/employer/post_job_access.dart';
import 'package:second_careers/models/employer/post_job_listing.dart';
import 'package:second_careers/services/employer/post_job_service.dart';
import 'package:second_careers/store/employer/employer_nav_store.dart';
import 'package:second_careers/store/employer/post_job_store.dart';
import 'package:second_careers/store/employer/post_listings_store.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

class _Service implements PostJobService {
  _Service({this.drafts = const []});

  final List<PostJobListing> drafts;

  @override
  Future<PostJobAccess> fetchAccess() async => const PostJobAccess(userId: 7, companyName: 'Northwind Labs');

  @override
  Future<List<PostJobListing>> fetchDrafts() async => drafts;

  @override
  Future<List<PostJobListing>> fetchTemplates() async => const [];

  @override
  Future<PostJobListing> fetchJob(String id, {bool drafted = false}) async =>
      PostJobListing.fromJson({'id': id, 'job_title': 'Chief Financial Officer', 'job_overview': 'Lead finance, treasury and reporting for a growing company.'});

  @override
  Future<String> saveDraft(Map<String, dynamic> body) async => '201';

  @override
  Future<PublishResult> publish(Map<String, dynamic> body, {required bool isEdit}) async => (jobId: '1', shareUrl: 'https://example.com/job/1');

  @override
  Future<void> deleteDraft(String id) async {}
}

/// Reads the asset from disk; the bundle's real I/O does not complete under the test clock after the first test.
Future<PostJobJson> _loadJson() async =>
    PostJobJson.fromMap(jsonDecode(File('assets/json/employer/post_job.json').readAsStringSync()) as Map<String, dynamic>);

Future<PostJobStore> _pump(WidgetTester tester, _Service service, {String? editJobId}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final store = PostJobStore(service, allowedUsers: '[7]', loadJson: _loadJson);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<PostJobStore>.value(value: store),
        ChangeNotifierProvider<PostListingsStore>.value(value: PostListingsStore(service)),
        ChangeNotifierProvider(create: (_) => EmployerNavStore()),
      ],
      child: MaterialApp(theme: AppTheme.light, home: PostJobScreen(editJobId: editJobId)),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('shows the start page with the three ways to post', (tester) async {
    await _pump(tester, _Service());
    expect(find.text('How would you like to post your job?'), findsOneWidget);
    expect(find.text('Post a new job'), findsOneWidget);
    expect(find.text('Use previously posted job template'), findsOneWidget);
    expect(find.text('Use draft'), findsOneWidget);
    expect(find.text('Create job'), findsOneWidget);
  });

  testWidgets('offers unfinished drafts when the page opens', (tester) async {
    final drafts = [PostJobListing.fromJson({'id': 1, 'job_title': 'Chief Financial Officer', 'city': 'Bengaluru'}, completedStep: '2')];
    await _pump(tester, _Service(drafts: drafts));
    expect(find.text('Continue your draft?'), findsOneWidget);
    expect(find.text('Start a new job'), findsOneWidget);
    await tester.tap(find.text('Continue draft'));
    await tester.pumpAndSettle();
    expect(find.text('Questions'), findsWidgets);
  });

  testWidgets('walks the form pages and shows the errors banner', (tester) async {
    final store = await _pump(tester, _Service());
    await tester.tap(find.text('Create job'));
    await tester.pumpAndSettle();
    expect(find.text('Job basics'), findsWidgets);
    expect(find.text('Shown only for selected employer accounts'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('need your attention'), findsOneWidget);
    expect(find.text('Job role is required'), findsOneWidget);

    store.useListing(PostJobListing.fromJson({'id': 1, 'job_title': 'x'}, completedStep: '1'), PostMode.draft);
    await tester.pumpAndSettle();
    expect(find.text('Skills and description'), findsWidgets);
    expect(find.text('Job description *'), findsOneWidget);

    store.useListing(PostJobListing.fromJson({'id': 1, 'job_title': 'x'}, completedStep: '2'), PostMode.draft);
    await tester.pumpAndSettle();
    expect(find.text('Additional questions'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the review page lists the sections with Edit buttons', (tester) async {
    final store = await _pump(tester, _Service());
    store.useListing(
      PostJobListing.fromJson({
        'id': 5,
        'job_title': 'VP, Operations',
        'job_overview': 'Run operations for the company.',
        'job_desc': '<p><strong>The role</strong></p><ul><li>One</li></ul>',
        'workplace_type': 'Hybrid',
        'skills': 'Budgeting',
      }),
      PostMode.template,
    );
    await tester.pumpAndSettle();
    expect(find.text('Review your job'), findsWidgets);
    expect(find.text('VP, Operations'), findsOneWidget);
    expect(find.text('Job overview'), findsOneWidget);
    expect(find.bySemanticsLabel('Edit Job overview'), findsOneWidget);
    expect(find.text('Publish job'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit mode opens on step 1 with Back and Next, no draft sheet', (tester) async {
    final store = await _pump(tester, _Service(), editJobId: '9');
    expect(find.text('Continue your draft?'), findsNothing);
    expect(find.text('Step 1 of 4 · Job basics'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Chief Financial Officer'), findsWidgets);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Workplace type is required'), findsOneWidget);
    expect(store.stage, PostStage.basics);
  });

  testWidgets('closing an edited job asks before discarding', (tester) async {
    final store = await _pump(tester, _Service(), editJobId: '9');
    expect(store.hasUnsavedChanges, isFalse);

    store.edit((f) => f.jobTitle = 'CEO');
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Discard your changes?'), findsNothing);
    expect(store.stage, PostStage.basics);
  });
}
