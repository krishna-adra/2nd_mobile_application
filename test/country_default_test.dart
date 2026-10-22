import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/common/user_summary.dart';
import 'package:second_careers/models/employer/employer_currency.dart';
import 'package:second_careers/models/employer/employer_plan_status.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/services/professional/pricing_service.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';
import 'package:second_careers/store/professional/pricing_store.dart';

import 'support/recording_client.dart';

Map<String, dynamic> _summaryReply(String country) => {
  'error_code': 0,
  'data': {
    'user_details': [
      {'first_name': 'Priya', 'email_id': 'p@x.com', 'country': country},
    ],
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the first All jobs call carries the country of the user summary',
    () async {
      final backend = RecordingBackend(
        replies: {'/user_dashboard_details': (_) => _summaryReply('India')},
      );
      final users = UserStore(UserService(backend.api));
      final jobs = JobsStore(JobsService(backend.api));
      await users.load();
      jobs.defaultCountry = users.summary!.country;
      await jobs.load(JobsTab.all);
      final call = backend.to('/professional_dashboard').first;
      expect(call.json['country'], 'India');
      expect(jobs.filters.country, 'India');
    },
  );

  test(
    'a filtered search sends the default country until it is removed',
    () async {
      final backend = RecordingBackend();
      final jobs = JobsStore(JobsService(backend.api))
        ..defaultCountry = 'India';
      await jobs.search(JobsTab.all, 'lead');
      expect(
        backend.to('/admin_jobs_meilisearch').single.json['country'],
        'India',
      );
      await jobs.applyFilters(jobs.filters.copyWith(country: ''));
      expect(jobs.filters.country, isEmpty);
      expect(backend.to('/admin_jobs_meilisearch').last.json['country'], '');
    },
  );

  group('pricing currency follows the summary country', () {
    test('employer status takes the country from the summary', () {
      final indian = const EmployerPlanStatus().withFallback(
        UserSummary.fromJson(
          _summaryReply('India')['data'] as Map<String, dynamic>,
        ),
      );
      final other = const EmployerPlanStatus().withFallback(
        UserSummary.fromJson(
          _summaryReply('Canada')['data'] as Map<String, dynamic>,
        ),
      );
      expect(indian.currency, EmployerCurrency.inr);
      expect(indian.gateway, 'razorpay');
      expect(other.currency, EmployerCurrency.usd);
      expect(other.gateway, 'stripe');
    });

    test('professional pricing switches INR and USD by country', () async {
      final backend = RecordingBackend(
        replies: {
          '/get_checkout_status': (_) => {
            'error_code': 200,
            'data': {'payment_status': 'active'},
          },
        },
      );
      final store = PricingStore(PricingService(backend.api));
      await store.load(country: 'India');
      expect(store.isIndianUser, isTrue);
      await store.refresh(country: 'United States');
      expect(store.isIndianUser, isFalse);
      expect(store.status!.gateway, 'stripe');
    });
  });
}
