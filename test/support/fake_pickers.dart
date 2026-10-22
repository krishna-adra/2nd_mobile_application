import 'dart:typed_data';

// ignore: depend_on_referenced_packages
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// A valid 1x1 PNG, so image previews can decode it.
final Uint8List kTinyPng = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0xF8,
  0xFF,
  0xFF,
  0x3F,
  0x00,
  0x05,
  0xFE,
  0x02,
  0xFE,
  0xA7,
  0x35,
  0x81,
  0x84,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

/// Counts calls to the image picker (camera and gallery) and answers with a
/// small in-memory JPEG named [name].
class FakeImagePicker extends ImagePickerPlatform
    with MockPlatformInterfaceMixin {
  FakeImagePicker({this.name = 'photo.jpg'});

  final String name;
  final List<ImageSource> sources = [];

  int get calls => sources.length;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    sources.add(source);
    return XFile.fromData(kTinyPng, name: name);
  }
}

/// Counts calls to the document picker and answers with an in-memory file.
class FakeFilePicker extends FilePickerPlatform
    with MockPlatformInterfaceMixin {
  FakeFilePicker({this.name = 'resume.pdf'});

  final String name;
  int calls = 0;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    calls++;
    return _MemoryFile(name);
  }
}

base class _MemoryFile extends PlatformFile {
  _MemoryFile(this.name);

  @override
  final String name;

  @override
  Uri get uri => Uri.parse('memory://$name');

  @override
  XFile get xFile => XFile.fromData(Uint8List.fromList([1, 2, 3]), name: name);

  @override
  Future<int?> length() async => 3;

  @override
  int? lengthSync() => 3;

  @override
  Stream<Uint8List> readAsByteStream() =>
      Stream.value(Uint8List.fromList([1, 2, 3]));

  @override
  Future<Uint8List> readAsBytes() async => Uint8List.fromList([1, 2, 3]);
}
