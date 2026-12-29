import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/common/app_routes.dart';
import 'package:second_careers/components/auth/apple_email_warning_sheet.dart';
import 'package:second_careers/components/auth/location_mismatch_dialog.dart';
import 'package:second_careers/models/employer/country_dial_code.dart';
import 'package:second_careers/models/professional/community_sso.dart';
import 'package:second_careers/services/auth/auth_service.dart';
import 'package:second_careers/services/common/deep_link_parser.dart';
import 'package:second_careers/services/professional/learning_service.dart';
import 'package:second_careers/validate/common/phone_location.dart';

import 'support/memory_token_storage.dart';
import 'support/recording_client.dart';

const String _host = 'devapp.2ndcareers.com';

void main() {
  final parser = DeepLinkParser(shareHost: _host, scheme: 'secondcareers', crypto: null);
  String invite(String email) => base64.encode(utf8.encode(email));

  group('sub-user invite link', () {
    test('opens the reset password page for the decoded email, no sign-in', () {
      final uri = Uri.parse('https://$_host/create_sub_user_password?email_id=${Uri.encodeQueryComponent(invite('sub.user@acme.com'))}');
      final intent = parser.parse(uri)!;
      final target = DeepLinkParser.targetFor(intent.kind, intent.value)!;
      expect(target.route, AppRoutes.resetPassword);
      expect(target.arguments, 'sub.user@acme.com');
      expect(target.isPublic, isTrue);
    });

    test('works from the custom scheme and keeps a + that arrived as a space', () {
      expect(DeepLinkParser.decodeInviteEmail(invite('a?b@x.co').replaceAll('+', ' ')), 'a?b@x.co');
      expect(parser.parse(Uri.parse('secondcareers://create_sub_user_password?email_id=${invite('a@b.co')}'))?.value, 'a@b.co');
    });

    test('a missing or bad email_id is invalid but still claimed', () {
      expect(parser.parse(Uri.parse('https://$_host/create_sub_user_password')), isNull);
      expect(parser.parse(Uri.parse('https://$_host/create_sub_user_password?email_id=@@@')), isNull);
      expect(parser.parse(Uri.parse('https://$_host/create_sub_user_password?email_id=${invite('not-an-email')}')), isNull);
      expect(parser.isClaimed(['create_sub_user_password']), isTrue);
    });
  });

  group('community link', () {
    test('carries sso and sig for the handshake', () {
      final intent = parser.parse(Uri.parse('https://$_host/professional/community?sso=S&sig=G'))!;
      final target = DeepLinkParser.targetFor(intent.kind, intent.value)!;
      expect(target.route, AppRoutes.community);
      final sso = target.arguments as CommunitySso;
      expect((sso.sso, sso.sig, sso.hasHandshake), ('S', 'G', true));
      expect(target.isPublic, isFalse);
    });

    test('without both params the page just opens', () {
      for (final url in ['https://$_host/professional/community', 'https://$_host/professional/community?sso=S']) {
        final intent = parser.parse(Uri.parse(url))!;
        expect(DeepLinkParser.targetFor(intent.kind, intent.value)!.arguments, isNull);
      }
    });
  });

  group('phone and location mismatch', () {
    const codes = [
      CountryDialCode(name: 'India', iso: 'in', dial: '91'),
      CountryDialCode(name: 'United States', iso: 'us', dial: '1'),
      CountryDialCode(name: 'Canada', iso: 'ca', dial: '1'),
    ];
    bool mismatch(String country, String code) => phoneLocationMismatch(country: country, countryCode: code, codes: codes);

    test('same country is fine, different asks', () {
      expect(mismatch('India', '+91'), isFalse);
      expect(mismatch('india', '+91'), isFalse);
      expect(mismatch('United States', '+91'), isTrue);
    });

    test('a shared code matches every country that uses it', () {
      expect(mismatch('Canada', '+1'), isFalse);
      expect(mismatch('United States', '+1'), isFalse);
      expect(mismatch('India', '+1'), isTrue);
    });

    test('no country or an unknown code does not ask', () {
      expect(mismatch('', '+91'), isFalse);
      expect(mismatch('India', '+999'), isFalse);
      expect(mismatch('India', '+'), isFalse);
    });
  });

  group('requests match the web', () {
    late RecordingBackend backend;
    setUp(() => backend = RecordingBackend());

    test('signup resume deletion posts email_id and file to /delete_file', () async {
      await AuthService(backend.api, MemoryTokenStorage()).deleteSignupResume(email: 'a@b.co', file: 'cv.pdf');
      expect(backend.requests.single.path, '/delete_file');
      expect(backend.requests.single.json, {'email_id': 'a@b.co', 'file': 'cv.pdf'});
    });

    test('resource read more posts partner_id and ignores failures', () async {
      final service = LearningService(backend.api);
      await service.countResourceView(7);
      expect(backend.requests.single.path, '/update_partner_view_count');
      expect(backend.requests.single.json, {'partner_id': 7});

      backend.replies['/update_partner_view_count'] = (_) => {'error_code': 500, 'message': 'no'};
      await service.countResourceView(8);
    });

    test('community SSO is a GET with sso, sig and email_id and returns redirect_url', () async {
      backend.replies['/sso'] = (_) => {'error_code': 0, 'data': {'redirect_url': 'https://community.example/x'}};
      final url = await LearningService(backend.api).fetchDiscourseUrl(sso: 'S', sig: 'G', email: 'a@b.co');
      expect(url, 'https://community.example/x');
      final r = backend.requests.single;
      expect((r.method, r.path), ('GET', '/sso'));
      expect(r.query, {'sso': 'S', 'sig': 'G', 'email_id': 'a@b.co'});
    });
  });

  group('sheets', () {
    Future<bool?> open(WidgetTester tester, Future<bool> Function(BuildContext) show, String tap) async {
      bool? result;
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) => TextButton(onPressed: () async => result = await show(context), child: const Text('open'))),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tap));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('location mismatch dialog: Yes continues, No stops', (tester) async {
      expect(await open(tester, LocationMismatchDialog.show, 'Yes'), isTrue);
      expect(await open(tester, LocationMismatchDialog.show, 'No'), isFalse);
    });

    testWidgets('apple email warning shows the web copy; Proceed and Close', (tester) async {
      expect(await open(tester, showAppleEmailWarningSheet, 'Proceed'), isTrue);
      expect(find.text('Please Don’t Hide Your Email'), findsNothing);
      expect(await open(tester, showAppleEmailWarningSheet, 'Close'), isFalse);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Please Don’t Hide Your Email'), findsOneWidget);
      expect(find.text(AppleEmailWarningSheet.body), findsOneWidget);
    });
  });
}
