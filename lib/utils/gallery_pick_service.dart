import 'package:image_picker/image_picker.dart';

import '../models/common/picked_document.dart';
import 'camera_capture_service.dart';

/// Opens the system photo picker (`image_picker`, gallery source). Only call
/// it after `PermissionGate` allowed photo access.
class GalleryPickService {
  GalleryPickService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// The chosen photo, or null when the user backs out.
  Future<PickedDocument?> pick() async {
    final shot = await _picker.pickImage(source: ImageSource.gallery);
    return shot == null ? null : documentFromXFile(shot);
  }
}
