import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../config/app_config.dart';
import 'download_fetcher.dart';
import 'download_notifier.dart';
import 'download_result.dart';
import 'download_storage.dart';
import 'permission_gate.dart';

export 'download_fetcher.dart' show DownloadFetcher, FetchedFile, resolveFileName;
export 'download_result.dart';

const int _kNotifyStep = 5;

/// The one way the app saves a file for the user: into Downloads, with a
/// progress and a "Download complete" notification (tap opens the file).
///
/// Order is fixed: storage permission first (Android 9 and below only; a
/// refusal ends the download and is asked again next time), then the
/// notification permission (a refusal never blocks the download), then the
/// write, which is verified against the byte count.
class DownloadService {
  DownloadService({
    DownloadStorage? storage,
    DownloadNotifier? notifier,
    this.gate = const PermissionGate(),
    DownloadFetcher? fetcher,
    String? apiHost,
  }) : fetcher = fetcher ?? DownloadFetcher(),
       apiHost = apiHost ?? Uri.tryParse(AppConfig.apiBaseUrl)?.host,
       storage = storage ?? const PlatformDownloadStorage(),
       notifier = notifier ?? LocalDownloadNotifier() {
    this.notifier.onTap = _handleTap;
  }

  /// Shared instance; tests build their own with fakes.
  static DownloadService instance = DownloadService();

  final DownloadStorage storage;
  final DownloadNotifier notifier;
  final PermissionGate gate;
  final DownloadFetcher fetcher;

  /// The only host that receives the caller's request headers (the token).
  final String? apiHost;
  int _nextId = 1;

  /// Saves [bytes] as [name] and notifies. Null when the user refused the
  /// storage permission. Throws [DownloadException] when the write fails.
  Future<DownloadResult?> download(
    BuildContext context, {
    required Uint8List bytes,
    required String name,
    required String mime,
  }) =>
      _run(context, name, (_) async => (bytes: bytes, name: name, mime: mime));

  /// Fetches [url] (redirects followed, [headers] only sent to the API host)
  /// and saves it like [download]. [onProgress] gets 0..1, or null while the
  /// size is unknown. Null when the storage permission was refused.
  Future<DownloadResult?> downloadUrl(
    BuildContext context,
    Uri url, {
    String? fileName,
    Map<String, String>? headers,
    void Function(double? fraction)? onProgress,
  }) => _run(
    context,
    resolveFileName(fileName: fileName, url: url),
    (report) => fetcher.fetch(
      url,
      fileName: fileName,
      headers: headers,
      headersHost: apiHost,
      onProgress: report,
    ),
    onProgress: onProgress,
  );

  Future<DownloadResult?> _run(
    BuildContext context,
    String hint,
    Future<FetchedFile> Function(void Function(double? fraction) report)
    fetch, {
    void Function(double? fraction)? onProgress,
  }) async {
    if (!await gate.ensure(context, AppPermission.downloads)) return null;
    final canNotify =
        context.mounted &&
        await gate.ensure(context, AppPermission.notification);
    final id = _nextId++;
    var lastPercent = -1;
    void report(double? fraction) {
      onProgress?.call(fraction);
      final percent = fraction == null ? null : (fraction * 100).floor();
      if (!canNotify || percent == null) return;
      if (percent - lastPercent < _kNotifyStep && percent != 100) return;
      lastPercent = percent;
      unawaited(
        _quietly(() => notifier.showProgress(id, hint, percent: percent)),
      );
    }

    try {
      if (canNotify) await _quietly(() => notifier.showProgress(id, hint));
      final file = await fetch(report);
      final result = await saveToDownloads(file.bytes, file.name, file.mime);
      if (canNotify && !result.isShared) {
        await _quietly(() => notifier.showComplete(id, result));
      }
      return result;
    } on Object {
      if (canNotify) await _quietly(() => notifier.showFailed(id, hint));
      rethrow;
    }
  }

  /// Writes the file (no permission or notification handling) and checks the
  /// platform wrote exactly [bytes].length bytes.
  Future<DownloadResult> saveToDownloads(
    Uint8List bytes,
    String name,
    String mime,
  ) async {
    final result = await storage.save(bytes, name, mime);
    if (result.size != bytes.length) {
      throw DownloadException(
        'Wrote ${result.size} of ${bytes.length} bytes for ${result.name}',
      );
    }
    return result.withBytes(bytes);
  }

  /// Posts the "Download complete" notification for an already saved file.
  Future<void> notifyComplete(DownloadResult result) =>
      notifier.showComplete(_nextId++, result);

  /// Opens [result] in another app; false when no app can show it.
  Future<bool> open(DownloadResult result) =>
      storage.open(result.uri, result.mime);

  /// Call once the app is up: opens the file when a notification tap started
  /// the app.
  Future<void> handleLaunchTap() async {
    String? payload;
    try {
      payload = await notifier.launchPayload();
    } on Object {
      return;
    }
    if (payload != null) await _handleTap(payload);
  }

  Future<void> _handleTap(String payload) async {
    final target = DownloadResult.parsePayload(payload);
    if (target != null) await storage.open(target.uri, target.mime);
  }

  /// A notification that fails to post must not fail the download.
  Future<void> _quietly(Future<void> Function() post) async {
    try {
      await post();
    } on Object {
      return;
    }
  }
}
