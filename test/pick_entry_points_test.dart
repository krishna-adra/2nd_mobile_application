import 'dart:io';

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
import 'package:second_careers/components/professional/jobs/job_apply_resume.dart';
import 'package:second_careers/components/professional/profile/photo_options_sheet.dart';
import 'package:second_careers/models/professional/profile_data.dart';
import 'package:second_careers/services/common/android_sdk.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

import 'support/fake_permissions.dart';
import 'support/fake_pickers.dart';

const int _kAndroid12 = 31;
const String _kSourceRoots = 'lib';
const List<String> _kPickerHelpers = [
  'file_picker_service.dart',
  'camera_capture_service.dart',
  'gallery_pick_service.dart',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeImagePicker images;
  late FakeFilePicker files;

  Future<FakePermissionPlatform> pumpApp(
    WidgetTester tester,
    Widget child, {
    required PermissionStatus status,
    PermissionStatus onRequest = PermissionStatus.denied,
    int sdk = _kAndroid12,
  }) async {
    final fake = FakePermissionPlatform(status, onRequest: onRequest);
    PermissionHandlerPlatform.instance = fake;
    images = FakeImagePicker();
    files = FakeFilePicker();
    ImagePickerPlatform.instance = images;
    FilePickerPlatform.instance = files;
    androidSdkOverride = () async => sdk;
    addTearDown(() => androidSdkOverride = null);
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: child),
      ),
    );
    return fake;
  }

  Widget photoSheet() => PhotoOptionsSheet(
    profile: ProfileData.fromJson(const {}),
    canRemove: false,
  );

  group('photo options sheet', () {
    testWidgets(
      'denied: Camera and Gallery open nothing and ask again',
      (tester) async {
        final fake = await pumpApp(
          tester,
          photoSheet(),
          status: PermissionStatus.denied,
        );
        final labels = {
          'Camera': PermissionCopy.camera,
          'Gallery': PermissionCopy.photos,
        };
        var asked = 0;
        for (final entry in labels.entries) {
          await tester.tap(find.text(entry.key));
          await tester.pumpAndSettle();
          expect(find.text(entry.value.why), findsOneWidget);
          await tester.tap(find.byType(JobActionButton));
          await tester.pumpAndSettle();
          asked++;
          expect(fake.requests, asked);
          expect(find.text(entry.value.deniedToast), findsOneWidget);
        }
        expect(images.calls, 0);
        expect(files.calls, 0);
      },
    );

    testWidgets(
      'granted: Camera and Gallery use the image picker; there is no Files tile',
      (tester) async {
        await pumpApp(tester, photoSheet(), status: PermissionStatus.granted);
        await tester.tap(find.text('Camera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gallery'));
        await tester.pumpAndSettle();
        expect(images.sources, [ImageSource.camera, ImageSource.gallery]);
        expect(find.text('Files'), findsNothing);
        expect(files.calls, 0);
      },
    );
  });

  group('job apply resume picker', () {
    Widget resume() => JobApplyResume(
      savedName: '',
      useSaved: false,
      file: null,
      onUseSavedChanged: (_) {},
      onFileChanged: (_) {},
    );

    testWidgets('denied: nothing is read, asks again next tap', (tester) async {
      final fake = await pumpApp(
        tester,
        resume(),
        status: PermissionStatus.denied,
      );
      for (var attempt = 1; attempt <= 2; attempt++) {
        await tester.tap(find.text('Upload your resume'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Allow file access').last);
        await tester.pumpAndSettle();
        expect(fake.requests, attempt);
        expect(find.text(PermissionCopy.files.deniedToast), findsOneWidget);
        expect(files.calls, 0);
      }
    });

    testWidgets('granted: opens the document picker once', (tester) async {
      var chosen = '';
      await pumpApp(
        tester,
        JobApplyResume(
          savedName: '',
          useSaved: false,
          file: null,
          onUseSavedChanged: (_) {},
          onFileChanged: (f) => chosen = f?.name ?? '',
        ),
        status: PermissionStatus.granted,
      );
      await tester.tap(find.text('Upload your resume'));
      await tester.pumpAndSettle();
      expect(files.calls, 1);
      expect(chosen, 'resume.pdf');
    });
  });

  test('no screen calls a picker plugin directly', () {
    final offenders = <String>[];
    final direct = RegExp(
      r'FilePicker\.platform|FilePicker\.pick|ImagePicker\(',
    );
    for (final entity in Directory(_kSourceRoots).listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (_kPickerHelpers.any(entity.path.endsWith)) continue;
      if (direct.hasMatch(entity.readAsStringSync())) {
        offenders.add(entity.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'route pickers through utils/pick_*.dart',
    );
  });
}
