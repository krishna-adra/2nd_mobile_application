import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../models/common/picked_document.dart';
import '../validate/common/file_rules.dart';

/// Opens the device file chooser for the types [FileRule] allows.
class FilePickerService {
  const FilePickerService();

  /// The chosen file, or null when the user backs out.
  Future<PickedDocument?> pick(FileRule rule) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: rule.extensions,
    );
    if (file == null) return null;
    return PickedDocument(
      name: file.name,
      size: await file.length() ?? 0,
      path: kIsWeb ? null : file.path,
      bytes: kIsWeb ? await file.readAsBytes() : null,
    );
  }
}
