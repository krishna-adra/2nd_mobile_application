import 'package:flutter/material.dart';

import '../services/common/download_service.dart';
import 'download_feedback.dart';
import 'external_link.dart';
import '../stylesheet/app_colors.dart';
import '../stylesheet/app_text.dart';
import 'toast.dart';

const String _kFailed = 'Could not download the file';

/// Where a [DownloadTrigger] stands.
class DownloadState {
  const DownloadState({this.isBusy = false, this.fraction});

  final bool isBusy;

  /// 0..1 while the size is known, null otherwise.
  final double? fraction;

  /// "45%" while known, "…" while busy without a size, "" when idle.
  String get percentLabel => !isBusy
      ? ''
      : fraction == null
      ? '…'
      : '${(fraction! * 100).floor()}%';
}

/// Starts an in-app download of [url] (never the browser) when the child it
/// builds calls `start`. While it runs the child gets a busy [DownloadState];
/// after it a snackbar offers Open / Share, or Retry (and, only after a
/// failure, "Open in browser").
///
/// ```dart
/// DownloadTrigger(
///   url: link,
///   builder: (context, state, start) => TextButton(
///     onPressed: state.isBusy ? null : start,
///     child: Text(state.isBusy ? state.percentLabel : 'Download'),
///   ),
/// )
/// ```
class DownloadTrigger extends StatefulWidget {
  const DownloadTrigger({
    super.key,
    required this.url,
    required this.builder,
    this.fileName,
    this.headers,
    this.service,
  });

  final String url;
  final String? fileName;
  final Map<String, String>? headers;
  final DownloadService? service;
  final Widget Function(
    BuildContext context,
    DownloadState state,
    VoidCallback start,
  )
  builder;

  @override
  State<DownloadTrigger> createState() => _DownloadTriggerState();
}

class _DownloadTriggerState extends State<DownloadTrigger> {
  DownloadState _state = const DownloadState();

  void _handleProgress(double? fraction) {
    if (!mounted) return;
    setState(() => _state = DownloadState(isBusy: true, fraction: fraction));
  }

  Future<void> _handleStart() async {
    if (_state.isBusy) return;
    setState(() => _state = const DownloadState(isBusy: true));
    try {
      await runUrlDownload(
        context,
        widget.url,
        fileName: widget.fileName,
        headers: widget.headers,
        service: widget.service,
        onProgress: _handleProgress,
      );
    } finally {
      if (mounted) setState(() => _state = const DownloadState());
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _state, _handleStart);
}

/// Downloads [url] in the app and reports the outcome with a snackbar: Open /
/// Share on success, Retry (plus "Open in browser", as a fallback only) on
/// failure. Use [DownloadTrigger] when the button should show progress.
Future<void> runUrlDownload(
  BuildContext context,
  String url, {
  String? fileName,
  Map<String, String>? headers,
  DownloadService? service,
  void Function(double? fraction)? onProgress,
}) async {
  final uri = parseExternalUrl(url);
  if (uri == null || !uri.scheme.startsWith('http')) {
    showToast(context, _kFailed);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final downloads = service ?? DownloadService.instance;
  try {
    final result = await downloads.downloadUrl(
      context,
      uri,
      fileName: fileName,
      headers: headers,
      onProgress: onProgress,
    );
    if (result != null && context.mounted) {
      showDownloadSnackbar(context, result: result, service: downloads);
    }
  } on Exception catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        _failureBar(
          e,
          onRetry: () => runUrlDownload(
            context,
            url,
            fileName: fileName,
            headers: headers,
            service: service,
            onProgress: onProgress,
          ),
          onBrowser: () => openUrl(context, url),
        ),
      );
  }
}

SnackBar _failureBar(
  Exception error, {
  required VoidCallback onRetry,
  required VoidCallback onBrowser,
}) {
  final reason = error is DownloadException ? error.message : _kFailed;
  return SnackBar(
    content: Row(
      children: [
        Expanded(child: Text('$_kFailed. $reason')),
        TextButton(
          onPressed: onBrowser,
          child: Text(
            'Open in browser',
            style: AppText.labelLarge.copyWith(color: AppColors.white),
          ),
        ),
      ],
    ),
    action: SnackBarAction(label: 'Retry', onPressed: onRetry),
  );
}
