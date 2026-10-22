import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/json/employer/post_job_json.dart';
import 'package:second_careers/models/employer/job_form.dart';
import 'package:second_careers/models/employer/job_modes.dart';
import 'package:second_careers/models/employer/post_job_access.dart';
import 'package:second_careers/models/employer/post_job_listing.dart';
import 'package:second_careers/services/api/api_exception.dart';
import 'package:second_careers/services/employer/post_job_service.dart';
import 'package:second_careers/store/employer/post_job_store.dart';
import 'package:second_careers/store/employer/post_listings_store.dart';

class _FakeService implements PostJobService {
  final List<Map<String, dynamic>> drafts = [];
  final List<({Map<String, dynamic> body, bool isEdit})> published = [];
  List<PostJobListing> draftList = const [];
  List<PostJobListing> templateList = const [];
  PostJobAccess access = const PostJobAccess(userId: 7, companyName: 'Northwind Labs');
  bool failDraft = false;
  String keyId = '201';
  final List<String> deleted = [];

  @override
  Future<PostJobAccess> fetchAccess() async => access;

  @override
  Future<List<PostJobListing>> fetchDrafts() async => draftList;

  @override
  Future<List<PostJobListing>> fetchTemplates() async => templateList;

  @override
  Future<PostJobListing> fetchJob(String id, {bool drafted = false}) async =>
      PostJobListing.fromJson({'id': id, 'job_title': 'Existing', 'job_overview': 'Existing overview text that is long enough.'});

  @override
  Future<String> saveDraft(Map<String, dynamic> body) async {
    if (failDraft) throw const ApiException('Could not save');
    drafts.add(body);
    return keyId;
  }

  @override
  Future<PublishResult> publish(Map<String, dynamic> body, {required bool isEdit}) async {
    published.add((body: body, isEdit: isEdit));
    return (jobId: '301', shareUrl: '');
  }

  @override
  Future<void> deleteDraft(String id) async => deleted.add(id);
}

PostJobJson _json() => PostJobJson.fromMap({
      'steps': [
        {'key': 'how', 'title': 'How to post'},
        {'key': 'basics', 'title': 'Job basics'},
        {'key': 'skills', 'title': 'Skills'},
        {'key': 'questions', 'title': 'Questions'},
        {'key': 'review', 'title': 'Review'},
      ],
      'post_options': [],
      'workplace_type': ['Hybrid'],
      'time_commitment': ['10-20 hours / week'],
      'time_zone': ['IST - Indian Standard Time (India)'],
      'job_type': ['Contract'],
      'duration': ['Months'],
      'schedule': [],
      'compensation': ['Paid', 'Volunteer Role'],
      'candidate_experience': [],
      'specialisation': ['Finance & Accounting'],
      'currencies': ['INR'],
      'yes_no': ['Yes', 'No'],
      'skills': ['Budgeting'],
    });

void _fillBasics(JobForm f) => f
  ..jobTitle = 'Chief Financial Officer'
  ..jobOverview = 'Lead finance, treasury and reporting for a growing company.'
  ..workplaceType = 'Hybrid'
  ..timeCommitment = '10-20 hours / week'
  ..locations = ['Mumbai, India']
  ..timeZone = 'IST - Indian Standard Time (India)'
  ..jobType = 'Contract'
  ..durationValue = '6'
  ..durationUnit = 'Months'
  ..isPaid = 'Volunteer Role';

void _fillSkills(JobForm f) => f
  ..skills = ['Budgeting']
  ..specialisation = 'Finance & Accounting'
  ..jobDesc = '<p>${'a' * 300}</p>';

void _fillQuestions(JobForm f) => f
  ..requiredResume = 'Yes'
  ..requiredCoverLetter = 'No'
  ..receiveNotification = 'Yes';

Future<PostJobStore> _started(_FakeService service, {String? editJobId}) async {
  final store = PostJobStore(service, loadJson: () async => _json(), allowedUsers: '[7]');
  await store.start(editJobId: editJobId);
  return store;
}

void main() {
  test('starts on the first page with the plan details loaded', () async {
    final store = await _started(_FakeService());
    expect(store.isLoading, isFalse);
    expect(store.stage, PostStage.how);
    expect(store.access.companyName, 'Northwind Labs');
    expect(store.showAboutCompany, isTrue);
    expect(store.form.receiveNotification, 'Yes');
  });

  test('a user outside the allow-list does not get the about-company box', () async {
    final service = _FakeService()..access = const PostJobAccess(userId: 8);
    expect((await _started(service)).showAboutCompany, isFalse);
  });

  test('Next shows the errors and stays on the page', () async {
    final store = await _started(_FakeService());
    store.startBlank();
    expect(store.stage, PostStage.basics);
    expect(await store.next(), isFalse);
    expect(store.stage, PostStage.basics);
    expect(store.errors['job_title'], 'Job role is required');
    expect(store.errorCount, greaterThan(5));
  });

  test('errors disappear as the fields are fixed', () async {
    final store = await _started(_FakeService());
    store.startBlank();
    await store.next();
    store.edit((f) => f.jobTitle = 'CFO');
    expect(store.errors.containsKey('job_title'), isFalse);
    expect(store.errors.containsKey('job_overview'), isTrue);
  });

  test('each completed step auto-saves a draft and keeps its key', () async {
    final service = _FakeService();
    final store = await _started(service);
    store.startBlank();
    store.edit(_fillBasics);
    expect(await store.next(), isTrue);
    expect(store.stage, PostStage.skills);
    expect(service.drafts.single['step'], 1);
    expect(service.drafts.single['key_id'], 0);
    expect(store.form.id, '201');
    expect(store.saveState, SaveState.saved);

    store.edit(_fillSkills);
    await store.next();
    expect(service.drafts.last['step'], 2);
    expect(service.drafts.last['key_id'], 201);
    expect(store.stage, PostStage.questions);
  });

  test('a failed draft save keeps the page and queues the message', () async {
    final service = _FakeService()..failDraft = true;
    final store = await _started(service);
    store.startBlank();
    store.edit(_fillBasics);
    expect(await store.next(), isFalse);
    expect(store.stage, PostStage.basics);
    expect(store.takeMessage(), 'Could not save');
    expect(store.takeMessage(), isNull);
  });

  test('templates do not auto-save and open on the review page', () async {
    final service = _FakeService();
    final store = await _started(service);
    final listing = PostJobListing.fromJson({'id': 101, 'job_title': 'VP, Operations', 'job_overview': 'x'});
    store.useListing(listing, PostMode.template);
    expect(store.stage, PostStage.review);
    expect(store.autoSaves, isFalse);
    expect(store.form.id, '101');
  });

  test('a draft resumes at the step after the last saved one', () async {
    final store = await _started(_FakeService());
    final draft = PostJobListing.fromJson({'id': 201, 'job_title': 'CFO'}, completedStep: '2');
    store.useListing(draft, PostMode.draft);
    expect(store.stage, PostStage.questions);
    expect(store.autoSaves, isTrue);
  });

  test('publishing with a missing field opens the first page that needs it', () async {
    final store = await _started(_FakeService());
    store.startBlank();
    store.edit(_fillBasics);
    store.edit(_fillQuestions);
    store.useListing(PostJobListing.fromJson({'id': 1, 'job_title': 'x'}), PostMode.template);
    expect(await store.publish(), isFalse);
    expect(store.stage, PostStage.basics);
    expect(store.errors, isNotEmpty);
  });

  test('a complete post is published once and returns to the review after an edit', () async {
    final service = _FakeService();
    final store = await _started(service);
    store.startBlank();
    store.edit(_fillBasics);
    store.edit(_fillSkills);
    store.edit(_fillQuestions);
    store.editSection(PostStage.basics);
    expect(await store.next(), isTrue);
    expect(store.stage, PostStage.review);

    expect(await store.publish(), isTrue);
    expect(service.published.single.isEdit, isFalse);
    expect(service.published.single.body['job_status'], 'opened');
    expect(store.result?.jobId, '301');
  });

  test('editing a posted job opens on the first form page with Previous and Next', () async {
    final service = _FakeService();
    final store = await _started(service, editJobId: '101');
    expect(store.isEdit, isTrue);
    expect(store.stage, PostStage.basics);
    expect(store.autoSaves, isFalse);
    expect(store.form.id, '101');
    expect(store.hasUnsavedChanges, isFalse);
    expect(store.back(), isFalse);

    expect(await store.next(), isFalse);
    expect(store.stage, PostStage.basics);
    expect(store.errors['workplace_type'], 'Workplace type is required');

    store.edit(_fillBasics);
    expect(store.hasUnsavedChanges, isTrue);
    expect(await store.next(), isTrue);
    expect(store.stage, PostStage.skills);
    expect(await store.next(), isFalse);
    expect(store.errors['skills'], 'Skills are required');
    expect(store.back(), isTrue);
    expect(store.stage, PostStage.basics);
    expect(await store.next(), isTrue);

    store.edit(_fillSkills);
    expect(await store.next(), isTrue);
    expect(store.stage, PostStage.questions);
    store.edit(_fillQuestions);
    expect(await store.next(), isTrue);
    expect(store.stage, PostStage.review);
    expect(service.drafts, isEmpty, reason: 'edit mode never auto-saves a draft');

    store.editSection(PostStage.skills);
    expect(await store.next(), isTrue);
    expect(store.stage, PostStage.questions);

    store.edit((f) {});
    store.editSection(PostStage.review);
    expect(await store.publish(), isTrue);
    expect(service.published.single.isEdit, isTrue);
    expect(service.published.single.body['key_id'], 101);
    expect(service.published.single.body['job_status'], 'opened');
    expect(store.hasUnsavedChanges, isFalse);
  });

  test('back steps through the pages and leaves from the first', () async {
    final store = await _started(_FakeService());
    store.startBlank();
    expect(store.back(), isTrue);
    expect(store.stage, PostStage.how);
    expect(store.back(), isFalse);
  });

  group('PostListingsStore', () {
    final drafts = [
      PostJobListing.fromJson({'id': 1, 'job_title': 'Chief Financial Officer', 'job_status': 'drafted'}),
      PostJobListing.fromJson({'id': 2, 'job_title': 'VP, Operations', 'job_status': 'drafted'}),
    ];
    final jobs = [
      PostJobListing.fromJson({'id': 10, 'job_title': 'Head of People', 'job_status': 'closed'}),
      PostJobListing.fromJson({'id': 11, 'job_title': 'Analyst', 'job_status': 'opened'}),
    ];

    test('loads, filters, searches and sorts', () async {
      final service = _FakeService()
        ..draftList = drafts
        ..templateList = jobs;
      final store = PostListingsStore(service);
      await store.load(ListingKind.templates);
      expect(store.visible(ListingKind.templates).map((j) => j.id), ['10', '11']);
      expect(store.statuses(ListingKind.templates), ['closed', 'opened']);

      store.setStatus('opened');
      expect(store.visible(ListingKind.templates).single.title, 'Analyst');
      store.setStatus(kAllStatuses);
      store.setQuery('head');
      expect(store.visible(ListingKind.templates).single.id, '10');
      store.setQuery('');
      store.setSort(ListingSort.title);
      expect(store.visible(ListingKind.templates).first.title, 'Analyst');
      store.setSort(ListingSort.oldest);
      expect(store.visible(ListingKind.templates).first.id, '11');
    });

    test('selecting and deleting a draft', () async {
      final service = _FakeService()..draftList = drafts;
      final store = PostListingsStore(service);
      await store.load(ListingKind.drafts);
      store.select('1');
      expect(store.selected?.title, 'Chief Financial Officer');
      expect(await store.deleteDraft('1'), isNull);
      expect(service.deleted, ['1']);
      expect(store.all(ListingKind.drafts).map((d) => d.id), ['2']);
      expect(store.selectedId, isNull);
    });
  });
}
