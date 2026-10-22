import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;

import '../models/common/picked_document.dart';
import '../services/common/permission_gate.dart';
import '../validate/common/file_rules.dart';
import 'file_picker_service.dart';
import 'gallery_pick_service.dart';
import 'toast.dart';

const String _kPickerFailed = 'Could not open your files. Please try again.';

/// Lets the user choose a document (or an image from the files app) and checks
/// it against [rule]. Nothing is opened until [gate] allows file access (only
/// needed on Android 12 and below). Shows the web's error toast and returns
/// null when access is refused, the file is rejected or nothing is chosen.
Future<PickedDocument?> pickValidatedFile(
  BuildContext context,
  FileRule rule, {
  FilePickerService service = const FilePickerService(),
  PermissionGate gate = const PermissionGate(),
}) {
  return _guardedPick(
    context,
    rule,
    gate,
    AppPermission.files,
    () => service.pick(rule),
  );
}

/// Lets the user choose a photo from the gallery (system photo picker) and
/// checks it against [rule]. Photo access is asked first, every time.
Future<PickedDocument?> pickGalleryPhoto(
  BuildContext context,
  FileRule rule, {
  GalleryPickService? service,
  PermissionGate gate = const PermissionGate(),
}) {
  return _guardedPick(
    context,
    rule,
    gate,
    AppPermission.photos,
    () => (service ?? GalleryPickService()).pick(),
  );
}

Future<PickedDocument?> _guardedPick(
  BuildContext context,
  FileRule rule,
  PermissionGate gate,
  AppPermission kind,
  Future<PickedDocument?> Function() pick,
) async {
  if (!await gate.ensure(context, kind) || !context.mounted) return null;
  final PickedDocument? file;
  try {
    file = await pick();
  } on PlatformException {
    if (context.mounted) showToast(context, _kPickerFailed);
    return null;
  }
  if (file == null || !context.mounted) return null;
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
