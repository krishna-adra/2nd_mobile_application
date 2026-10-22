import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/services/professional/user_service.dart';
import 'package:second_careers/store/common/user_store.dart';

import '../support/memory_token_storage.dart';

const String _ok = '{"error_code":0,"message":"ok","data":{}}';
const Duration _latency = Duration(milliseconds: 20);

void main() {
  late Map<String, int> calls;
  late ApiClient api;

  setUp(() {
    calls = {};
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        calls.update(request.url.path, (v) => v + 1, ifAbsent: () => 1);
        await Future<void>.delayed(_latency);
        return http.Response(_ok, 200);
      }),
    );
  });

  test('identical read-only GETs in flight share one request', () async {
    await Future.wait([
      api.get(ApiEndpoints.userDashboardDetails),
      api.get(ApiEndpoints.userDashboardDetails),
      api.get(ApiEndpoints.userDashboardDetails),
    ]);
    expect(calls[ApiEndpoints.userDashboardDetails], 1);
    await api.get(ApiEndpoints.userDashboardDetails);
    expect(
      calls[ApiEndpoints.userDashboardDetails],
      2,
      reason: 'a finished call is not reused',
    );
  });

  test('a GET that changes data, and every POST, are never shared', () async {
    await Future.wait([
      api.get(ApiEndpoints.deleteUserResume),
      api.get(ApiEndpoints.deleteUserResume),
    ]);
    await Future.wait([
      api.post(ApiEndpoints.professionalJobSave),
      api.post(ApiEndpoints.professionalJobSave),
    ]);
    expect(calls[ApiEndpoints.deleteUserResume], 2);
    expect(calls[ApiEndpoints.professionalJobSave], 2);
  });

  test(
    'a failed shared GET fails every caller and the next call retries',
    () async {
      var attempts = 0;
      final failing = ApiClient(
        tokens: MemoryTokenStorage(),
        client: MockClient((request) async {
          attempts++;
          return http.Response('not json', 200);
        }),
      );
      Future<Object> outcome() => failing
          .get(ApiEndpoints.userDashboardDetails)
          .then<Object>((_) => 'ok', onError: (Object e) => e);
      final results = await Future.wait([outcome(), outcome()]);
      expect(attempts, 1);
      expect(results.every((r) => r is! String), isTrue);
      await outcome();
      expect(attempts, 2);
    },
  );

  test('a user refresh tells listeners once, not once for the loading flag and once for the data', () async {
    final store = UserStore(UserService(api));
    var notifications = 0;
    store.addListener(() => notifications++);
    await store.refresh();
    expect(notifications, 1);
    store.dispose();
  });
}
