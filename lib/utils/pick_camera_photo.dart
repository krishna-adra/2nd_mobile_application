import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/common/picked_document.dart';
import '../validate/common/file_rules.dart';
import '../services/common/permission_gate.dart';
import 'camera_capture_service.dart';
import 'toast.dart';

const String _kDeniedMessage =
    'Camera access is off. Allow it in Settings to take a photo.';
const String _kUnavailableMessage = 'No camera is available on this device.';
const String _kSettingsLabel = 'Open settings';

/// Takes a photo with the device camera (asking for camera access first with
/// [gate]) and checks it against [rule]. Toasts
/// the reason (with an "Open settings" action when access was denied) and
/// returns null when nothing usable was captured.
Future<PickedDocument?> pickCameraPhoto(
  BuildContext context,
  FileRule rule, {
  CameraCaptureService? service,
  PermissionGate gate = const PermissionGate(),
  Future<bool> Function() openSettings = openAppSettings,
}) async {
  if (!await gate.ensure(context, AppPermission.camera) || !context.mounted) {
    return null;
  }
  final result = await (service ?? CameraCaptureService()).capture();
  if (!context.mounted) return null;
  switch (result.outcome) {
    case CameraOutcome.cancelled:
      return null;
    case CameraOutcome.unavailable:
      showToast(context, _kUnavailableMessage);
      return null;
    case CameraOutcome.denied:
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(_kDeniedMessage),
            action: SnackBarAction(
              label: _kSettingsLabel,
              onPressed: openSettings,
            ),
          ),
        );
      return null;
    case CameraOutcome.captured:
      final file = result.file!;
      final error = validatePickedFile(
        name: file.name,
        size: file.size,
        rule: rule,
      );
      if (error != null) {
        showToast(context, error);
        return null;
      }
      return file;
  }
}
