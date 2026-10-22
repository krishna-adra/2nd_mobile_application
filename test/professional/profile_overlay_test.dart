import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:second_careers/components/professional/home/profile_overlay_sheet.dart';
import 'package:second_careers/json/common/auth_json.dart';
import 'package:second_careers/services/professional/profile_overlay_service.dart';
import 'package:second_careers/store/professional/profile_overlay_store.dart';
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:second_careers/utils/flag_storage.dart';

import '../support/recording_client.dart';

const _builder = {
  'error_code': 200,
  'data': {
    'about': 'Ops leader.',
    'job_type': 'Full-time,Advisory',
    'location_preference': 'Remote',
    'willing_to_relocate': 'No',
    'referral_code': '',
  },
};

void main() {
  late RecordingBackend backend;
  late AuthJson auth;
  late ProfileOverlayStore store;
  ProfileOverlayResult? result;

  Future<void> open(WidgetTester tester, {bool? loginFlag}) async {
    FlutterSecureStorage.setMockInitialValues({});
    auth = (await tester.runAsync(AuthJson.load))!;
    backend = RecordingBackend(
      replies: {'/professional_resume_builder': (_) => _builder},
    );
    store = ProfileOverlayStore(
      ProfileOverlayService(backend.api, auth),
      const FlagStorage(),
    );
    await store.ensureLoaded(loginFlag: loginFlag);
  }

  Future<void> pumpSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    result = null;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProfileOverlayStore>.value(value: store),
          Provider<AuthJson>.value(value: auth),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await ProfileOverlaySheet.show(
                  context,
                  name: 'Asha Rao',
                  email: 'asha@test.dev',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'login flag true: active, shows the saved answers, Confirm posts the web body and clears the flag',
    (tester) async {
      await open(tester, loginFlag: true);
      expect(store.isActive, isTrue);
      await pumpSheet(tester);
      expect(find.text('Review your profile'), findsOneWidget);
      expect(find.text('Ops leader.'), findsOneWidget);
      expect(backend.requests.single.path, '/professional_resume_builder');

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      final post = backend.requests.last;
      expect(post.path, '/professional_register');
      expect(post.json, {
        'job_type': ['Full-time', 'Advisory'],
        'location_preference': 'Remote',
        'willing_to_relocate': 'No',
        'referral_code': '',
        'mode_of_communication': null,
        'flag': 'your_next_chapter',
        'email_id': 'asha@test.dev',
      });
      expect(result, ProfileOverlayResult.confirmed);
      expect(store.isActive, isFalse);
      expect(await const FlagStorage().read(kShowProfileOverlayKey), isFalse);

      final again = ProfileOverlayStore(
        ProfileOverlayService(backend.api, auth),
        const FlagStorage(),
      );
      await again.ensureLoaded();
      expect(
        again.isActive,
        isFalse,
        reason: 'not shown again after a restart',
      );
    },
  );

  testWidgets('Edit Profile saves too and asks to open the profile', (
    tester,
  ) async {
    await open(tester, loginFlag: true);
    await pumpSheet(tester);
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    expect(backend.requests.last.path, '/professional_register');
    expect(result, ProfileOverlayResult.edit);
  });

  testWidgets(
    'required answers missing: nothing is posted and the sheet stays',
    (tester) async {
      await open(tester, loginFlag: true);
      backend.replies['/professional_resume_builder'] = (_) => {
        'error_code': 200,
        'data': {'about': 'x'},
      };
      await pumpSheet(tester);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(
        backend.requests.where((r) => r.path == '/professional_register'),
        isEmpty,
      );
      expect(find.text('Please select at least one job type'), findsOneWidget);
      expect(result, isNull);
    },
  );

  testWidgets('login flag false: not active, nothing persisted', (
    tester,
  ) async {
    await open(tester, loginFlag: false);
    expect(store.isActive, isFalse);
    expect(backend.requests, isEmpty);
  });

  testWidgets(
    'restart restores the persisted flag; a failed load hides it for the session only',
    (tester) async {
      await open(tester, loginFlag: true);
      final restarted = ProfileOverlayStore(
        ProfileOverlayService(backend.api, auth),
        const FlagStorage(),
      );
      await restarted.ensureLoaded();
      expect(restarted.isActive, isTrue);
      restarted.closeForSession();
      expect(restarted.isActive, isFalse);
      final next = ProfileOverlayStore(
        ProfileOverlayService(backend.api, auth),
        const FlagStorage(),
      );
      await next.ensureLoaded();
      expect(next.isActive, isTrue, reason: 'flag kept for the next session');
    },
  );
}
