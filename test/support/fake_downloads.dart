import 'dart:typed_data';

import 'package:second_careers/services/common/download_notifier.dart';
import 'package:second_careers/services/common/download_service.dart';
import 'package:second_careers/services/common/download_storage.dart';

/// In-memory Downloads folder. A taken name becomes `name (1).ext` like the
/// Android implementation. [shortBy] reports fewer bytes than were given.
class FakeDownloadStorage implements DownloadStorage {
  FakeDownloadStorage({this.shortBy = 0, this.opens = true});

  final Map<String, Uint8List> files = {};
  final List<String> opened = [];
  int shortBy;
  bool opens;
  Object? failWith;

  @override
  Future<DownloadResult> save(Uint8List bytes, String name, String mime) async {
    final error = failWith;
    if (error != null) throw error;
    var free = name;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final ext = dot > 0 ? name.substring(dot) : '';
    for (var n = 1; files.containsKey(free); n++) {
      free = '$base ($n)$ext';
    }
    files[free] = Uint8List.fromList(bytes);
    return DownloadResult(
      uri: 'content://downloads/$free',
      name: free,
      mime: mime,
      size: bytes.length - shortBy,
      path: '/storage/emulated/0/Download/$free',
    );
  }

  @override
  Future<bool> open(String uri, String mime) async {
    opened.add(uri);
    return opens;
  }
}

/// Records every notification call as a readable line.
class FakeDownloadNotifier implements DownloadNotifier {
  FakeDownloadNotifier({this.launch});

  final List<String> calls = [];
  String? launch;
  bool failToPost = false;
  void Function(String payload)? tapHandler;

  @override
  set onTap(void Function(String payload) handler) => tapHandler = handler;

  void _record(String call) {
    if (failToPost) throw StateError('notification blocked');
    calls.add(call);
  }

  @override
  Future<void> showProgress(int id, String name, {int? percent}) async =>
      _record(percent == null ? 'progress:$name' : 'progress:$name:$percent');

  @override
  Future<void> showComplete(int id, DownloadResult result) async =>
      _record('complete:${result.name}:${result.toPayload()}');

  @override
  Future<void> showFailed(int id, String name) async => _record('failed:$name');

  @override
  Future<String?> launchPayload() async => launch;
}
