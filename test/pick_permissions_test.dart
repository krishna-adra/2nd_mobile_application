import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart'
    show PermissionHandlerPlatform;
import 'package:second_careers/components/common/sheets/permission_copy.dart';
import 'package:second_careers/components/professional/jobs/job_action_button.dart';
import 'package:second_careers/services/common/android_sdk.dart';
import 'package:second_careers/services/common/permission_gate.dart'
    show AppPermission;
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:second_careers/utils/pick_camera_photo.dart';
import 'package:second_careers/utils/pick_file.dart';
import 'package:second_careers/validate/common/file_rules.dart';

import 'support/fake_permissions.dart';
import 'support/fake_pickers.dart';

const int _kAndroid12 = 31;
const int _kAndroid13 = 33;

/// One picker entry point, the permission copy it shows and what it opens.
class _Entry {
  const _Entry(this.name, this.copy, this.sdk, this.run, this.calls);

  final String name;
  final PermissionCopy copy;
  final int sdk;
  final Future<Object?> Function(BuildContext) run;
  final int Function(FakeImagePicker, FakeFilePicker) calls;
}

final List<_Entry> _entries = [
  _Entry(
    'camera',
    PermissionCopy.camera,
    _kAndroid13,
    (c) => pickCameraPhoto(c, FileRules.profileImage),
    (i, f) => i.calls,
  ),
  _Entry(
    'gallery (photos, Android 13)',
    PermissionCopy.photos,
    _kAndroid13,
    (c) => pickGalleryPhoto(c, FileRules.profileImage),
    (i, f) => i.calls,
  ),
  _Entry(
    'gallery (storage, Android 12)',
    PermissionCopy.photos,
    _kAndroid12,
    (c) => pickGalleryPhoto(c, FileRules.profileImage),
    (i, f) => i.calls,
  ),
  _Entry(
    'files (storage, Android 12)',
    PermissionCopy.files,
    _kAndroid12,
    (c) => pickValidatedFile(c, FileRules.applyDocument),
    (i, f) => f.calls,
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeImagePicker images;
  late FakeFilePicker files;
  late BuildContext ctx;

  Future<FakePermissionPlatform> arrange(
    WidgetTester tester,
    _Entry entry,
    PermissionStatus status, {
    PermissionStatus onRequest = PermissionStatus.granted,
  }) async {
    final fake = FakePermissionPlatform(status, onRequest: onRequest);
    PermissionHandlerPlatform.instance = fake;
    images = FakeImagePicker();
    files = FakeFilePicker();
    ImagePickerPlatform.instance = images;
    FilePickerPlatform.instance = files;
    androidSdkOverride = () async => entry.sdk;
    addTearDown(() => androidSdkOverride = null);
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
    return fake;
  }

  for (final entry in _entries) {
    group(entry.name, () {
      testWidgets('granted opens the picker once, no sheet', (tester) async {
        final fake = await arrange(tester, entry, PermissionStatus.granted);
        final file = await entry.run(ctx);
        expect(file, isNotNull);
        expect(entry.calls(images, files), 1);
        expect(fake.requests, 0);
        expect(find.text(entry.copy.title), findsNothing);
      });

      testWidgets('limited access opens the picker', (tester) async {
        await arrange(tester, entry, PermissionStatus.limited);
        await entry.run(ctx);
        expect(entry.calls(images, files), 1);
        expect(find.text(entry.copy.title), findsNothing);
      });

      testWidgets('allow then OS grant continues without a second tap', (
        tester,
      ) async {
        final fake = await arrange(tester, entry, PermissionStatus.denied);
        final result = entry.run(ctx);
        await tester.pumpAndSettle();
        expect(find.text(entry.copy.why), findsOneWidget);
        expect(entry.calls(images, files), 0);
        await tester.tap(find.byType(JobActionButton));
        await tester.pumpAndSettle();
        expect(await result, isNotNull);
        expect(fake.requests, 1);
        expect(entry.calls(images, files), 1);
      });

      testWidgets('refused: nothing opens, toast, next try asks again', (
        tester,
      ) async {
        final fake = await arrange(
          tester,
          entry,
          PermissionStatus.denied,
          onRequest: PermissionStatus.denied,
        );
        for (var attempt = 1; attempt <= 2; attempt++) {
          final result = entry.run(ctx);
          await tester.pumpAndSettle();
          await tester.tap(find.byType(JobActionButton));
          await tester.pumpAndSettle();
          expect(await result, isNull);
          expect(find.text(entry.copy.deniedToast), findsOneWidget);
          expect(fake.requests, attempt);
          expect(entry.calls(images, files), 0);
        }
      });

      testWidgets('Not now opens nothing and shows the toast', (tester) async {
        final fake = await arrange(tester, entry, PermissionStatus.denied);
        final result = entry.run(ctx);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Not now'));
        await tester.pumpAndSettle();
        expect(await result, isNull);
        expect(fake.requests, 0);
        expect(find.text(entry.copy.deniedToast), findsOneWidget);
        expect(entry.calls(images, files), 0);
      });

      testWidgets('revoked later: asks again on the next attempt', (
        tester,
      ) async {
        final fake = await arrange(tester, entry, PermissionStatus.granted);
        await entry.run(ctx);
        fake.status = PermissionStatus.denied;
        final result = entry.run(ctx);
        await tester.pumpAndSettle();
        expect(find.text(entry.copy.why), findsOneWidget);
        await tester.tap(find.text('Not now'));
        await tester.pumpAndSettle();
        await result;
        expect(entry.calls(images, files), 1);
      });

      testWidgets('permanently denied: settings, then opens once granted', (
        tester,
      ) async {
        final fake = await arrange(
          tester,
          entry,
          PermissionStatus.permanentlyDenied,
        );
        fake.onSettings = () => fake.status = PermissionStatus.granted;
        final result = entry.run(ctx);
        await tester.pumpAndSettle();
        expect(find.text(entry.copy.blockedWhy), findsOneWidget);
        expect(entry.calls(images, files), 0);
        await tester.tap(find.text('Open settings'));
        await tester.pumpAndSettle();
        expect(entry.calls(images, files), 0);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        expect(await result, isNotNull);
        expect(fake.requests, 0);
        expect(entry.calls(images, files), 1);
      });
    });
  }

  group('per-OS mapping', () {
    final cases = <(String, AppPermission, int, Permission?)>[
      ('photos on Android 13', AppPermission.photos, 33, Permission.photos),
      ('photos on Android 14', AppPermission.photos, 34, Permission.photos),
      ('photos on Android 12', AppPermission.photos, 32, Permission.storage),
      ('files on Android 12', AppPermission.files, 32, Permission.storage),
      ('files on Android 13', AppPermission.files, 33, null),
      ('camera anywhere', AppPermission.camera, 33, Permission.camera),
    ];
    for (final (label, kind, sdk, expected) in cases) {
      test(label, () async {
        expect(await kind.resolve(() async => sdk), expected);
      });
    }
  });
}
