import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
// Transitive packages of image_picker, used to fake the platform layer.
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:second_careers/utils/camera_capture_service.dart';
import 'package:second_careers/utils/pick_camera_photo.dart';
import 'package:second_careers/validate/common/file_rules.dart';

import '../support/fake_permissions.dart';

class _FakePicker extends ImagePickerPlatform with MockPlatformInterfaceMixin {
  _FakePicker({this.shot, this.error});

  final XFile? shot;
  final PlatformException? error;
  ImageSource? source;
  ImagePickerOptions? options;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    this.source = source;
    this.options = options;
    if (error != null) throw error!;
    return shot;
  }
}

final Directory _dir = Directory.systemTemp.createTempSync('camera_test');

XFile _photo(String name) {
  final file = File('${_dir.path}/$name')..writeAsBytesSync([1, 2, 3]);
  return XFile(file.path);
}

CameraCaptureService _service(_FakePicker fake) {
  ImagePickerPlatform.instance = fake;
  return CameraCaptureService();
}

void main() {
  setUp(
    () => PermissionHandlerPlatform.instance = FakePermissionPlatform(
      PermissionStatus.granted,
    ),
  );

  tearDownAll(() => _dir.deleteSync(recursive: true));

  test(
    'camera success opens the camera with the size and quality limits',
    () async {
      final fake = _FakePicker(shot: _photo('shot.jpg'));
      final result = await _service(fake).capture();
      expect(result.outcome, CameraOutcome.captured);
      expect(result.file!.name, 'shot.jpg');
      expect(result.file!.size, 3);
      expect(fake.source, ImageSource.camera);
      expect(fake.options!.maxWidth, 1600);
      expect(fake.options!.imageQuality, 85);
    },
  );

  test('cancel, denied and no camera map to their outcomes', () async {
    expect(
      (await _service(_FakePicker()).capture()).outcome,
      CameraOutcome.cancelled,
    );
    final denied = _FakePicker(
      error: PlatformException(code: 'camera_access_denied'),
    );
    expect((await _service(denied).capture()).outcome, CameraOutcome.denied);
    final none = _FakePicker(
      error: PlatformException(code: 'no_available_camera'),
    );
    expect((await _service(none).capture()).outcome, CameraOutcome.unavailable);
  });

  Future<BuildContext> pumpHost(WidgetTester tester) async {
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

  testWidgets('denied shows a toast with Open settings that opens settings', (
    tester,
  ) async {
    final ctx = await pumpHost(tester);
    var opened = false;
    final service = _service(
      _FakePicker(error: PlatformException(code: 'camera_access_denied')),
    );
    final file = await tester.runAsync(
      () => pickCameraPhoto(
        ctx,
        FileRules.profileImage,
        service: service,
        openSettings: () async => opened = true,
      ),
    );
    await tester.pumpAndSettle();
    expect(file, isNull);
    expect(find.text('Open settings'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    expect(opened, isTrue);
  });

  testWidgets('a captured photo passes validation and a bad type is rejected', (
    tester,
  ) async {
    final ctx = await pumpHost(tester);
    final good = await tester.runAsync(
      () => pickCameraPhoto(
        ctx,
        FileRules.profileImage,
        service: _service(_FakePicker(shot: _photo('a.jpg'))),
      ),
    );
    expect(good?.name, 'a.jpg');
    final bad = await tester.runAsync(
      () => pickCameraPhoto(
        ctx,
        FileRules.profileImage,
        service: _service(_FakePicker(shot: _photo('a.gif'))),
      ),
    );
    await tester.pump();
    expect(bad, isNull);
    expect(
      find.text(FileRules.profileImage.invalidTypeMessage),
      findsOneWidget,
    );
  });
}
