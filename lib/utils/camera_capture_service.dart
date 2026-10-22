import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

import '../models/common/picked_document.dart';

const double _kMaxCaptureWidth = 1600;
const int _kCaptureQuality = 85;
const String _kDeniedCode = 'camera_access_denied';
const String _kFallbackName = 'camera-photo.jpg';

/// How a camera capture ended.
enum CameraOutcome { captured, cancelled, denied, unavailable }

/// The result of [CameraCaptureService.capture]; [file] is set only when
/// [outcome] is [CameraOutcome.captured].
typedef CameraResult = ({CameraOutcome outcome, PickedDocument? file});

/// Opens the device camera through `image_picker` and hands the photo back as
/// a [PickedDocument], the same shape the file picker produces.
class CameraCaptureService {
  CameraCaptureService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<CameraResult> capture() async {
    final XFile? shot;
    try {
      shot = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: _kMaxCaptureWidth,
        imageQuality: _kCaptureQuality,
      );
    } on PlatformException catch (e) {
      final outcome = e.code == _kDeniedCode
          ? CameraOutcome.denied
          : CameraOutcome.unavailable;
      return (outcome: outcome, file: null);
    }
    if (shot == null) return (outcome: CameraOutcome.cancelled, file: null);
    final file = await documentFromXFile(shot);
    return (outcome: CameraOutcome.captured, file: file);
  }
}

/// Wraps an image from `image_picker` as a [PickedDocument] (a path when the
/// platform gives one, otherwise the bytes).
Future<PickedDocument> documentFromXFile(XFile shot) async {
  final base = shot.name.split(RegExp(r'[\\/]')).last;
  final name = base.contains('.') ? base : _kFallbackName;
  final hasPath = shot.path.isNotEmpty;
  return PickedDocument(
    name: name,
    size: await shot.length(),
    path: hasPath ? shot.path : null,
    bytes: hasPath ? null : await shot.readAsBytes(),
  );
}
