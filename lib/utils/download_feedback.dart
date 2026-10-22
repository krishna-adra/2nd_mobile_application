import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../services/common/download_service.dart';
import '../stylesheet/app_colors.dart';
import '../stylesheet/app_text.dart';

const String _kNoApp = 'No app to open this file';

/// Snackbar after a save: "Saved to Downloads · name" with Open and Share.
/// Share uses the bytes kept on [result].
void showDownloadSnackbar(
  BuildContext context, {
  required DownloadResult result,
  DownloadService? service,
}) {
  final downloads = service ?? DownloadService.instance;
  final messenger = ScaffoldMessenger.of(context);

  Future<void> handleOpen() async {
    if (await downloads.open(result)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(_kNoApp),
          action: SnackBarAction(
            label: 'Share',
            onPressed: () => shareDownload(result),
          ),
        ),
      );
  }

  void handleShare() => shareDownload(result);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Expanded(child: Text('Saved to Downloads · ${result.name}')),
            TextButton(
              onPressed: handleShare,
              child: Text(
                'Share',
                style: AppText.labelLarge.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
        action: SnackBarAction(label: 'Open', onPressed: handleOpen),
      ),
    );
}

/// Opens the system share sheet for a saved file.
Future<void> shareDownload(DownloadResult result) async {
  final bytes = result.bytes;
  if (bytes == null) return;
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: result.mime, name: result.name)],
      fileNameOverrides: [result.name],
      subject: result.name,
    ),
  );
}
