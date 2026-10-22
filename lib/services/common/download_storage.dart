import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'download_result.dart';

/// Where downloaded files go. Replaced by a fake in tests.
abstract class DownloadStorage {
  /// Writes [bytes] as [name] (a free name: `file (1).xlsx` on a clash) and
  /// reports what was written.
  Future<DownloadResult> save(Uint8List bytes, String name, String mime);

  /// Opens a saved file in another app; false when none can show [mime].
  Future<bool> open(String uri, String mime);
}

/// Android: `MainActivity` writes to the public Downloads folder (MediaStore
/// on Android 10+, the Download directory below). iOS has no shared folder to
/// write to, so the share sheet ("Save to Files") stands in.
class PlatformDownloadStorage implements DownloadStorage {
  const PlatformDownloadStorage();

  static const MethodChannel _channel = MethodChannel(
    'com.secondcareers.second_careers/downloads',
  );

  @override
  Future<DownloadResult> save(Uint8List bytes, String name, String mime) async {
    if (!Platform.isAndroid) return _share(bytes, name, mime);
    final map = await _channel.invokeMapMethod<String, Object?>('save', {
      'bytes': bytes,
      'name': name,
      'mime': mime,
    });
    if (map == null) throw const DownloadException('No answer from storage');
    return DownloadResult(
      uri: map['uri'] as String,
      name: map['name'] as String,
      mime: mime,
      size: (map['size'] as num).toInt(),
      path: map['path'] as String?,
    );
  }

  @override
  Future<bool> open(String uri, String mime) async {
    if (!Platform.isAndroid) return false;
    return await _channel.invokeMethod<bool>('open', {
          'uri': uri,
          'mime': mime,
        }) ??
        false;
  }

  Future<DownloadResult> _share(
    Uint8List bytes,
    String name,
    String mime,
  ) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mime, name: name)],
        fileNameOverrides: [name],
        subject: name,
      ),
    );
    return DownloadResult(
      uri: '',
      name: name,
      mime: mime,
      size: bytes.length,
      isShared: true,
    );
  }
}
