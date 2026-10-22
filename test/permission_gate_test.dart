import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart'
    show PermissionHandlerPlatform;
import 'package:second_careers/components/common/sheets/permission_copy.dart';
import 'package:second_careers/services/common/permission_gate.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

import 'support/fake_permissions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<BuildContext> pumpHost(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  Future<FakePermissionPlatform> setUpFake(
    PermissionStatus status, {
    PermissionStatus onRequest = PermissionStatus.granted,
  }) async {
    final fake = FakePermissionPlatform(status, onRequest: onRequest);
    PermissionHandlerPlatform.instance = fake;
    return fake;
  }

  testWidgets('granted proceeds without any sheet', (tester) async {
    final fake = await setUpFake(PermissionStatus.granted);
    final ctx = await pumpHost(tester);
    final ok = await const PermissionGate().ensure(ctx, AppPermission.camera);
    expect(ok, isTrue);
    expect(fake.requests, 0);
    expect(find.text(PermissionCopy.camera.title), findsNothing);
  });

  testWidgets(
    'denied shows the explainer, then requests and proceeds on Allow',
    (tester) async {
      final fake = await setUpFake(PermissionStatus.denied);
      final ctx = await pumpHost(tester);
      final result = const PermissionGate().ensure(ctx, AppPermission.camera);
      await tester.pumpAndSettle();
      expect(find.text('Allow camera access'), findsOneWidget);
      expect(find.text(PermissionCopy.camera.why), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      await tester.tap(find.text('Allow camera'));
      await tester.pumpAndSettle();
      expect(await result, isTrue);
      expect(fake.requests, 1);
    },
  );

  testWidgets('Not now does not call the OS', (tester) async {
    final fake = await setUpFake(PermissionStatus.denied);
    final ctx = await pumpHost(tester);
    final result = const PermissionGate().ensure(
      ctx,
      AppPermission.notification,
    );
    await tester.pumpAndSettle();
    expect(find.text('Stay in the loop'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
    expect(fake.requests, 0);
  });

  testWidgets('refused at the OS dialog shows a toast and returns false', (
    tester,
  ) async {
    await setUpFake(
      PermissionStatus.denied,
      onRequest: PermissionStatus.permanentlyDenied,
    );
    final ctx = await pumpHost(tester);
    final result = const PermissionGate().ensure(ctx, AppPermission.camera);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow camera'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
    expect(find.text(PermissionCopy.camera.deniedToast), findsOneWidget);
  });

  testWidgets(
    'permanently denied opens settings and continues after resume when granted',
    (tester) async {
      final fake = await setUpFake(PermissionStatus.permanentlyDenied);
      fake.onSettings = () => fake.status = PermissionStatus.granted;
      final ctx = await pumpHost(tester);
      final result = const PermissionGate().ensure(ctx, AppPermission.camera);
      await tester.pumpAndSettle();
      expect(find.text(PermissionCopy.camera.blockedWhy), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(fake.settingsOpened, 1);
      expect(fake.requests, 0);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(await result, isTrue);
    },
  );

  testWidgets('back from settings without granting returns false', (
    tester,
  ) async {
    final fake = await setUpFake(PermissionStatus.permanentlyDenied);
    final ctx = await pumpHost(tester);
    final result = const PermissionGate().ensure(
      ctx,
      AppPermission.notification,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await result, isFalse);
    expect(fake.settingsOpened, 1);
  });
}
