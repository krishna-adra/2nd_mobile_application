import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/api/mock_fixtures.dart';
import 'package:second_careers/utils/hash.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('employer calls read assets/mock/employer first', () async {
    final res = await readMockFixture(EmployerEndpoints.userDashboardDetails, role: UserRole.employer);
    final user = ((res.data as Map)['user_details'] as List).first as Map;
    expect(user['user_role'], 'employer');
  });

  test('professional calls keep the top-level fixtures', () async {
    final res = await readMockFixture(ApiEndpoints.userDashboardDetails, role: UserRole.professional);
    final user = ((res.data as Map)['user_details'] as List).first as Map;
    expect(user['user_role'], 'professional');
  });

  test('an employer without its own fixture falls back to the shared one', () async {
    final res = await readMockFixture(ApiEndpoints.helpVideosDetails, role: UserRole.employer);
    expect(res.data, isA<List<dynamic>>());
  });

  test('mock login signs in as employer for an employer email', () async {
    final header = basicAuthHeader('employer@example.test', 'placeholder');
    final res = await readMockFixture(ApiEndpoints.login, role: UserRole.professional, authHeaders: {'Authorization': header});
    expect((res.data as Map)['user_role'], 'employer');
  });

  test('mock login stays professional for any other email', () async {
    final header = basicAuthHeader('someone@example.test', 'placeholder');
    final res = await readMockFixture(ApiEndpoints.login, role: UserRole.professional, authHeaders: {'Authorization': header});
    expect((res.data as Map)['user_role'], 'professional');
  });
}
