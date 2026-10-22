import 'dart:typed_data';

/// A file the user chose on the device. Mobile gives a [path]; web gives
/// [bytes] only.
class PickedDocument {
  const PickedDocument({
    required this.name,
    required this.size,
    this.path,
    this.bytes,
  });

  final String name;
  final int size;
  final String? path;
  final Uint8List? bytes;
}
