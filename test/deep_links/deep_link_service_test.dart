import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/app/employer/employer_routes.dart';
import 'package:second_careers/app/professional/jobs/jobs_routes.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/common/deep_link_parser.dart';
import 'package:second_careers/services/common/deep_link_service.dart';
import 'package:second_careers/services/common/shared_link_resolver.dart';
import 'package:second_careers/utils/url_crypto.dart';

const String _host = 'devapp.2ndcareers.com';
const String _jobUrl = 'https://$_host/professional/jobs/all_jobs/BFE1ptocDp1KIPCLVigCZgr0xO2wCOyJIGcLHgEfOfN';
const String _poolUrl = 'https://$_host/employer/pool/3DftKzSBUzqDtsOfJF89OK';

class _Harness {
  _Harness({this.signedIn = true, this.role = UserRole.professional, http.Client? client}) {
    service = DeepLinkService(
      navigatorKey: key,
      parser: DeepLinkParser(shareHost: _host, scheme: 'secondcareers', crypto: UrlCrypto('test-secret')),
      resolver: SharedLinkResolver(shareBaseUrl: 'https://$_host', client: client),
      isSignedIn: () => signedIn,
      currentRole: () => role,
      showMessage: messages.add,
      openExternal: external.add,
    );
  }

  final key = GlobalKey<NavigatorState>();
  late final DeepLinkService service;
  bool signedIn;
  UserRole role;
  final messages = <String>[];
  final external = <String>[];
  final opened = <String>[];

  Widget app(String initial) => MaterialApp(
        navigatorKey: key,
        navigatorObservers: [service],
        initialRoute: initial,
        onGenerateRoute: (s) {
          if (s.name != AppRoutes.splash && s.name != AppRoutes.onboarding && s.name != AppRoutes.login) opened.add('${s.name}|${s.arguments}');
          return MaterialPageRoute<void>(builder: (_) => Scaffold(body: Text('page ${s.name}')), settings: s);
        },
      );

  NavigatorState get nav => key.currentState!;
}

void main() {
  testWidgets('warm start signed in opens the job once, ignoring a repeat', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.app(AppRoutes.home));
    await h.service.handleUri(Uri.parse(_jobUrl));
    await tester.pumpAndSettle();
    await h.service.handleUri(Uri.parse(_jobUrl));
    await tester.pumpAndSettle();
    expect(h.opened.where((o) => o.startsWith(JobsRoutes.detail)), ['${JobsRoutes.detail}|12345']);
  });

  testWidgets('a link open on screen is not pushed again later', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.app(AppRoutes.home));
    await h.service.handleUri(Uri.parse(_jobUrl));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await h.service.handleUri(Uri.parse('$_jobUrl?x=1'));
    await tester.pumpAndSettle();
    expect(h.opened.where((o) => o.startsWith(JobsRoutes.detail)).length, 1);
  });

  testWidgets('cold start waits for the splash to finish', (tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.app(AppRoutes.splash));
    await h.service.handleUri(Uri.parse(_jobUrl));
    await tester.pumpAndSettle();
    expect(h.opened, isEmpty);
    expect(h.service.pending, isNotNull);
    unawaited(h.nav.pushReplacementNamed(AppRoutes.home));
    await tester.pumpAndSettle();
    expect(h.opened, contains('${JobsRoutes.detail}|12345'));
    expect(h.service.pending, isNull);
  });

  testWidgets('signed out: login first, the link continues after login', (tester) async {
    final h = _Harness(signedIn: false);
    await tester.pumpWidget(h.app(AppRoutes.onboarding));
    await h.service.handleUri(Uri.parse(_jobUrl));
    await tester.pumpAndSettle();
    expect(find.text('page ${AppRoutes.login}'), findsOneWidget);
    expect(h.service.pending, isNotNull);

    h.signedIn = true;
    unawaited(h.nav.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false));
    await tester.pumpAndSettle();
    expect(h.opened, ['${AppRoutes.home}|null', '${JobsRoutes.detail}|12345']);
    expect(h.service.pending, isNull);
  });

  testWidgets('role mismatch shows a message instead of navigating', (tester) async {
    final h = _Harness(role: UserRole.employer);
    await tester.pumpWidget(h.app(EmployerRoutes.home));
    await h.service.handleUri(Uri.parse(_jobUrl));
    await tester.pumpAndSettle();
    expect(h.opened, ['${EmployerRoutes.home}|null']);
    expect(h.messages.single, contains('professionals'));
  });

  testWidgets('employer opens the pool profile', (tester) async {
    final h = _Harness(role: UserRole.employer);
    await tester.pumpWidget(h.app(EmployerRoutes.home));
    await h.service.handleUri(Uri.parse(_poolUrl));
    await tester.pumpAndSettle();
    expect(h.opened.last, '${EmployerRoutes.poolProfile}|108577');
  });

  testWidgets('shared job page resolves its job id first', (tester) async {
    final client = MockClient((req) async {
      expect(req.url.toString(), 'https://$_host/api/s3_jobs?id=abc123');
      return http.Response('{"success":true,"data":{"job_id":777}}', 200);
    });
    final h = _Harness(client: client);
    await tester.pumpWidget(h.app(AppRoutes.home));
    await h.service.handleUri(Uri.parse('https://$_host/professional_shared_job?id=abc123'));
    await tester.pumpAndSettle();
    expect(h.opened.last, '${JobsRoutes.detail}|777');
  });

  testWidgets('unreadable shared page and bad tokens show a message, unknown paths go external', (tester) async {
    final h = _Harness(client: MockClient((_) async => http.Response('{}', 500)));
    await tester.pumpWidget(h.app(AppRoutes.home));
    await h.service.handleUri(Uri.parse('https://$_host/professional_shared_job?id=abc123'));
    await h.service.handleUri(Uri.parse('https://$_host/professional/jobs/all_jobs/garbage'));
    await h.service.handleUri(Uri.parse('secondcareers://pricing'));
    await tester.pumpAndSettle();
    expect(h.messages.length, 2);
    expect(h.external, ['https://$_host/pricing']);
    expect(h.opened, ['${AppRoutes.home}|null']);
  });

  testWidgets('sub-user invite opens reset password for the email while signed out', (tester) async {
    final h = _Harness(signedIn: false);
    await tester.pumpWidget(h.app(AppRoutes.login));
    await h.service.handleUri(Uri.parse('https://$_host/create_sub_user_password?email_id=c3ViQGFjbWUuY29t'));
    await tester.pumpAndSettle();
    expect(h.opened, ['${AppRoutes.resetPassword}|sub@acme.com']);
    expect(h.service.pending, isNull);
  });
}
