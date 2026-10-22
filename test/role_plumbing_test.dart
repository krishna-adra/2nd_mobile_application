import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/api_endpoints.dart';
import 'package:second_careers/services/auth/auth_service.dart';
import 'package:second_careers/store/common/role_store.dart';
import 'package:second_careers/store/common/session_store.dart';

import 'support/memory_role_storage.dart';
import 'support/memory_token_storage.dart';

const String _okBody = '{"error_code":0,"message":"ok","data":{}}';
const String _probePath = '/user_dashboard_details';
const String _expiredBody = '{"error_code":401,"message":"Token expired","data":{}}';
const String _renewalBody = '{"error_code":0,"message":"ok","data":{"access_token":"renewed"}}';

String _loginBody(String role) =>
    '{"error_code":0,"message":"ok","data":{"access_token":"issued-$role","user_role":"$role","Registration_status":"","payment_status":"Active","pricing_category":"Premium"}}';

void main() {
  late MemoryTokenStorage tokens;
  late MemoryRoleStorage roleStorage;
  late List<http.BaseRequest> sent;
  late String loginRole;
  late ApiClient api;
  late RoleStore roles;
  late SessionStore session;

  setUp(() {
    tokens = MemoryTokenStorage();
    roleStorage = MemoryRoleStorage();
    sent = [];
    loginRole = 'employer';
    api = ApiClient(
      tokens: tokens,
      client: MockClient((request) async {
        sent.add(request);
        final body = request.url.path == ApiEndpoints.login ? _loginBody(loginRole) : _okBody;
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    );
    roles = RoleStore(roleStorage, api);
    session = SessionStore(AuthService(api, tokens), tokens, roles);
  });

  group('UserRole', () {
    test('employer sub-admins and recruiters count as employers', () {
      expect(UserRole.fromBackend('employer'), UserRole.employer);
      expect(UserRole.fromBackend('employer_sub_admin'), UserRole.employer);
      expect(UserRole.fromBackend('recruiter'), UserRole.employer);
    });

    test('everything else is a professional', () {
      expect(UserRole.fromBackend('professional'), UserRole.professional);
      expect(UserRole.fromBackend(''), UserRole.professional);
      expect(UserRole.fromStored('garbage'), UserRole.professional);
      expect(UserRole.fromStored('employer'), UserRole.employer);
    });
  });

  group('x-role header and token', () {
    test('defaults to professional with the professional token', () async {
      await tokens.save('pro-token');
      await api.get(_probePath);
      expect(sent.single.headers['x-role'], 'professional');
      expect(sent.single.headers['Authorization'], 'Bearer pro-token');
    });

    test('employer calls send x-role employer with the employer token only', () async {
      await tokens.save('pro-token');
      await tokens.save('emp-token', role: UserRole.employer);
      await roles.setRole(UserRole.employer);
      await api.get(_probePath);
      expect(sent.single.headers['x-role'], 'employer');
      expect(sent.single.headers['Authorization'], 'Bearer emp-token');
    });

    test('an employer without a token sends no Authorization header', () async {
      await tokens.save('pro-token');
      await roles.setRole(UserRole.employer);
      await api.get(_probePath);
      expect(sent.single.headers.containsKey('Authorization'), isFalse);
    });

    test('one-off auth headers keep the role header', () async {
      await roles.setRole(UserRole.employer);
      await api.post(ApiEndpoints.login, authHeaders: {'Authorization': 'Basic placeholder'});
      expect(sent.single.headers['x-role'], 'employer');
      expect(sent.single.headers['Authorization'], 'Basic placeholder');
    });

    test('the role is persisted when set', () async {
      await roles.setRole(UserRole.employer);
      expect(roleStorage.stored, UserRole.employer);
      expect(api.role, UserRole.employer);
    });
  });

  group('login and logout', () {
    test('an employer login stores the token by role and switches the app to employer', () async {
      final result = await session.login('employer@example.test', 'placeholder');
      expect(result?.isEmployer, isTrue);
      expect(roles.role, UserRole.employer);
      expect(roleStorage.stored, UserRole.employer);
      expect(tokens.tokens[UserRole.employer], 'issued-employer');
      expect(tokens.tokens.containsKey(UserRole.professional), isFalse);
      expect(session.isSignedIn, isTrue);
      await api.get(_probePath);
      expect(sent.last.headers['x-role'], 'employer');
    });

    test('a professional login keeps the professional role and token', () async {
      loginRole = 'professional';
      await session.login('pro@example.test', 'placeholder');
      expect(roles.role, UserRole.professional);
      expect(tokens.tokens[UserRole.professional], 'issued-professional');
    });

    test('logout clears every token, resets the role and bumps the epoch', () async {
      await session.login('employer@example.test', 'placeholder');
      await tokens.save('pro-token');
      final epoch = session.epoch;

      await session.logout();

      expect(tokens.tokens, isEmpty);
      expect(roles.role, UserRole.professional);
      expect(api.role, UserRole.professional);
      expect(roleStorage.stored, isNull);
      expect(session.isSignedIn, isFalse);
      expect(session.session, isNull);
      expect(session.epoch, epoch + 1);
      await api.get(_probePath);
      expect(sent.last.headers['x-role'], 'professional');
    });
  });

  test('token renewal saves the new token under the current role', () async {
    var calls = 0;
    final renewing = ApiClient(
      tokens: tokens,
      client: MockClient((request) async {
        calls++;
        final isRenewal = request.url.path == ApiEndpoints.renewAccessToken;
        final String body;
        if (isRenewal) {
          body = _renewalBody;
        } else {
          body = calls == 1 ? _expiredBody : _okBody;
        }
        return http.Response(body, 200, headers: {'content-type': 'application/json'});
      }),
    )..role = UserRole.employer;
    await tokens.save('old', role: UserRole.employer);

    await renewing.get(_probePath);

    expect(tokens.tokens[UserRole.employer], 'renewed');
    expect(tokens.tokens.containsKey(UserRole.professional), isFalse);
  });
}

