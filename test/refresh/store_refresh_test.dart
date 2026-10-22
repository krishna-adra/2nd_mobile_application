import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/home_job.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/models/employer/pool_professional.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/applicant_outreach_service.dart';
import 'package:second_careers/services/employer/applicants_service.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';
import 'package:second_careers/services/employer/employer_pricing_service.dart';
import 'package:second_careers/services/employer/employer_profile_service.dart';
import 'package:second_careers/services/professional/help_service.dart';
import 'package:second_careers/services/professional/home_service.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/services/professional/learning_service.dart';
import 'package:second_careers/services/professional/notifications_service.dart';
import 'package:second_careers/services/professional/pricing_service.dart';
import 'package:second_careers/services/professional/profile_service.dart';
import 'package:second_careers/services/professional/scout_service.dart';
import 'package:second_careers/store/employer/applicant_detail_store.dart';
import 'package:second_careers/store/employer/applicants_store.dart';
import 'package:second_careers/store/employer/best_fit_store.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';
import 'package:second_careers/store/employer/employer_pool_store.dart';
import 'package:second_careers/store/employer/employer_pricing_store.dart';
import 'package:second_careers/store/employer/employer_profile_store.dart';
import 'package:second_careers/store/employer/home_job_detail_store.dart';
import 'package:second_careers/store/employer/invited_applicants_store.dart';
import 'package:second_careers/store/employer/pool_candidate_store.dart';
import 'package:second_careers/store/professional/help_store.dart';
import 'package:second_careers/store/professional/home_store.dart';
import 'package:second_careers/store/professional/job_detail_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';
import 'package:second_careers/store/professional/learning_store.dart';
import 'package:second_careers/store/professional/notifications_store.dart';
import 'package:second_careers/store/professional/on_demand_store.dart';
import 'package:second_careers/store/professional/pricing_store.dart';
import 'package:second_careers/store/professional/profile_store.dart';
import 'package:second_careers/store/professional/scout_archive_store.dart';

import '../support/recording_client.dart';

const Duration _kTimeout = Duration(seconds: 5);

Map<String, dynamic> _jobs() => {
  'error_code': 0,
  'data': [
    {'id': 1, 'job_title': 'One', 'total_count': 1},
  ],
};

Map<String, dynamic> _list() => {'error_code': 0, 'data': <dynamic>[]};

/// Every store's pull-to-refresh must call its endpoint again (no cache) and
/// complete its future, so the spinner can end.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordingBackend backend;

  setUp(() => backend = RecordingBackend());

  Future<void> expectRecalled(
    String path,
    Future<void> Function() refresh,
  ) async {
    await refresh().timeout(_kTimeout);
    final before = backend.to(path).length;
    expect(before, greaterThan(0), reason: '$path is called by the first run');
    await refresh().timeout(_kTimeout);
    expect(
      backend.to(path).length,
      greaterThan(before),
      reason: '$path is called again',
    );
  }

  group('professional', () {
    test('home', () {
      final store = HomeStore(HomeService(backend.api));
      return expectRecalled(
        ApiEndpoints.professionalUpdatedHome,
        store.refresh,
      );
    });
    test('learning', () {
      final store = LearningStore(LearningService(backend.api));
      return expectRecalled(ApiEndpoints.getMarketplace, store.refresh);
    });
    test('on demand', () {
      backend.replies[ApiEndpoints.professionalCommunity] = (_) => _list();
      final store = OnDemandStore(LearningService(backend.api));
      return expectRecalled(ApiEndpoints.professionalCommunity, store.refresh);
    });
    test('profile', () {
      final store = ProfileStore(ProfileService(backend.api));
      return expectRecalled(
        ApiEndpoints.professionalProfileDashboard,
        store.refresh,
      );
    });
    test('help', () {
      backend.replies[ApiEndpoints.helpVideosDetails] = (_) => _list();
      final store = HelpStore(HelpService(backend.api));
      return expectRecalled(ApiEndpoints.helpVideosDetails, store.refresh);
    });
    test('pricing', () {
      final store = PricingStore(PricingService(backend.api));
      return expectRecalled(ApiEndpoints.getCheckoutStatus, store.refresh);
    });
    test('notifications', () {
      final store = NotificationsStore(NotificationsService(backend.api));
      return expectRecalled(ApiEndpoints.professionalNotifications, store.load);
    });

    test('job detail refetches the same job', () {
      backend.replies[ApiEndpoints.selectedJobDetails] = (_) => _jobs();
      final service = JobsService(backend.api);
      final store = JobDetailStore(service, JobsStore(service));
      return expectRecalled(
        ApiEndpoints.selectedJobDetails,
        () => store.refresh(7),
      );
    });

    test('scout past searches and saved jobs', () async {
      final store = ScoutArchiveStore(ScoutService(backend.api));
      await expectRecalled(ApiEndpoints.jobScoutResults, store.loadPast);
      await expectRecalled(ApiEndpoints.jobScoutSavedJobs, store.loadSaved);
    });

    test('a jobs tab refreshes page 1 of its own endpoint only', () async {
      backend.replies[ApiEndpoints.professionalDashboard] = (_) => _jobs();
      final store = JobsStore(JobsService(backend.api));
      await store.load(JobsTab.all);
      final before = backend.requests.length;
      await store.refresh(JobsTab.all);
      expect(backend.requests.length, before + 1);
      expect(backend.requests.last.path, ApiEndpoints.professionalDashboard);
      expect(store.listOf(JobsTab.all).jobs, hasLength(1));
      expect(store.listOf(JobsTab.all).isLoading, isFalse);
    });

    test('a failed jobs refresh keeps the cards and reports why', () async {
      backend.replies[ApiEndpoints.professionalDashboard] = (_) => _jobs();
      final store = JobsStore(JobsService(backend.api));
      await store.load(JobsTab.all);
      backend.replies[ApiEndpoints.professionalDashboard] = (_) => {
        'error_code': 1,
        'message': 'boom',
      };
      await store.refresh(JobsTab.all);
      expect(store.listOf(JobsTab.all).jobs, hasLength(1));
      expect(store.refreshError, 'boom');
    });
  });

  group('employer', () {
    test('home dashboard', () {
      final store = EmployerHomeStore(EmployerHomeService(backend.api));
      return expectRecalled(EmployerEndpoints.homeDashboard, store.refresh);
    });
    test('profile', () {
      final store = EmployerProfileStore(EmployerProfileService(backend.api));
      return expectRecalled(EmployerEndpoints.profileDashboard, store.refresh);
    });
    test('pricing status', () {
      final store = EmployerPricingStore(EmployerPricingService(backend.api));
      return expectRecalled(EmployerEndpoints.checkoutStatus, store.refresh);
    });
    test('notifications', () {
      final store = NotificationsStore(
        NotificationsService(
          backend.api,
          listPath: EmployerEndpoints.notifications,
        ),
      );
      return expectRecalled(EmployerEndpoints.notifications, store.load);
    });
    test('pool first page', () {
      final store = EmployerPoolStore(EmployerPoolService(backend.api));
      return expectRecalled(EmployerEndpoints.poolDashboard, store.refresh);
    });
    test('applicants', () {
      final store = ApplicantsStore(ApplicantsService(backend.api));
      return expectRecalled(
        EmployerEndpoints.applicantsDashboard,
        store.refresh,
      );
    });
    test('best fit asks the backend even with a prefetched list', () async {
      final store = BestFitStore(ApplicantOutreachService(backend.api));
      await store.load(jobId: '5', jobTitle: 'CFO');
      await expectRecalled(EmployerEndpoints.bestFitApplicants, store.refresh);
    });
    test('invited applicants', () async {
      final store = InvitedApplicantsStore(
        ApplicantOutreachService(backend.api),
      );
      await store.load(jobId: '5');
      await expectRecalled(EmployerEndpoints.invitedApplicants, store.refresh);
    });
    test('pool profile', () async {
      final store = PoolCandidateStore(EmployerPoolService(backend.api));
      const summary = PoolProfessional(professionalId: 'P-1');
      await store.open(summary);
      await expectRecalled(
        EmployerEndpoints.poolCandidateDetail,
        () => store.refresh(summary),
      );
    });
    test('job details', () async {
      final store = HomeJobDetailStore(EmployerHomeService(backend.api));
      const job = HomeJob(
        id: '9',
        title: 'CFO',
        postedOn: '',
        status: HomeJobStatus.opened,
      );
      await store.load(job);
      await expectRecalled(
        EmployerEndpoints.getJobPost,
        () => store.refresh(job),
      );
    });
    test('applicant detail', () async {
      final store = ApplicantDetailStore(
        ApplicantsService(backend.api),
        ApplicantOutreachService(backend.api),
        ApplicantsStore(ApplicantsService(backend.api)),
      );
      await store.load(jobId: '1', professionalId: '2');
      await expectRecalled(
        EmployerEndpoints.applicantDetail,
        () => store.refresh(jobId: '1', professionalId: '2'),
      );
    });
  });
}
