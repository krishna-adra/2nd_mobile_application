import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/professional/jobs/jobs_routes.dart';
import 'package:second_careers/app/professional/learn/learn_routes.dart';
import 'package:second_careers/models/common/deep_link_target.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/common/deep_link_parser.dart';
import 'package:second_careers/utils/url_crypto.dart';

const String _host = 'devapp.2ndcareers.com';
const String _job = 'BFE1ptocDp1KIPCLVigCZgr0xO2wCOyJIGcLHgEfOfN';
const String _slug = 'm8lcO7lmcRWRSlTzYiaM7Qk4AuZYk9Qzcw6zuFnrSGm';
const String _pool = '3DftKzSBUzqDtsOfJF89OK';

void main() {
  final parser = DeepLinkParser(shareHost: _host, scheme: 'secondcareers', crypto: UrlCrypto('test-secret'));

  DeepLinkTarget? target(String url) {
    final intent = parser.parse(Uri.parse(url));
    return intent == null ? null : DeepLinkParser.targetFor(intent.kind, intent.value);
  }

  group('URL to route', () {
    final table = <String, (String, Object?, UserRole)>{
      'https://$_host/professional/jobs/all_jobs/$_job': (JobsRoutes.detail, 12345, UserRole.professional),
      'https://$_host/professional/jobs/saved_jobs/$_job': (JobsRoutes.detail, 12345, UserRole.professional),
      'https://$_host/professional/jobs/applied_jobs/$_job?role=professional': (JobsRoutes.detail, 12345, UserRole.professional),
      'https://DEVAPP.2ndcareers.com/professional/jobs/all_jobs/$_job/': (JobsRoutes.detail, 12345, UserRole.professional),
      'secondcareers://professional/jobs/all_jobs/$_job': (JobsRoutes.detail, 12345, UserRole.professional),
      'secondcareers:///professional/jobs/all_jobs/$_job': (JobsRoutes.detail, 12345, UserRole.professional),
      'https://$_host/employer/pool/$_pool?role=employer': (EmployerRoutes.poolProfile, '108577', UserRole.employer),
    };
    table.forEach((url, expected) {
      test(url, () {
        final t = target(url)!;
        expect(t.route, expected.$1);
        expect(t.arguments, expected.$2);
        expect(t.role, expected.$3);
      });
    });

    test('event slug opens the event detail', () {
      final t = target('https://$_host/professional/learning/$_slug')!;
      expect(t.route, LearnRoutes.eventDetail);
      expect(t.key, '${LearnRoutes.eventDetail}|intro-to-ai-2026');
    });

    test('public shared pages give an id to resolve', () {
      final job = parser.parse(Uri.parse('https://$_host/professional_shared_job?id=abc-123'))!;
      expect((job.kind, job.value), (DeepLinkKind.sharedJob, 'abc-123'));
      final profile = parser.parse(Uri.parse('https://$_host/shared_professional_profile?id=xyz'))!;
      expect(profile.kind, DeepLinkKind.sharedProfile);
    });
  });

  group('not opened as a route', () {
    final nulls = [
      'https://other.example.com/professional/jobs/all_jobs/$_job',
      'https://$_host/professional/jobs/all_jobs',
      'https://$_host/professional/jobs/all_jobs/garbage',
      'https://$_host/professional/learning/external_event?evt=$_job',
      'https://$_host/professional/learning/$_job',
      'https://$_host/employer/pool/garbage',
      'https://$_host/professional_shared_job',
      'https://$_host/professional_shared_job?id=../etc',
      'https://$_host/pricing',
      'ftp://$_host/professional/jobs/all_jobs/$_job',
    ];
    for (final url in nulls) {
      test(url, () => expect(parser.parse(Uri.parse(url)), isNull));
    }

    test('claimed paths are never sent to the browser', () {
      expect(parser.isClaimed(['professional', 'jobs', 'all_jobs', 'x']), isTrue);
      expect(parser.isClaimed(['pricing']), isFalse);
    });

    test('custom scheme maps onto the web url', () {
      expect(parser.webUrl(Uri.parse('secondcareers://pricing?a=1')), 'https://$_host/pricing?a=1');
    });

    test('without a secret ids cannot be read', () {
      final bare = DeepLinkParser(shareHost: _host, scheme: 'secondcareers', crypto: null);
      expect(bare.parse(Uri.parse('https://$_host/professional/jobs/all_jobs/$_job')), isNull);
    });
  });
}
