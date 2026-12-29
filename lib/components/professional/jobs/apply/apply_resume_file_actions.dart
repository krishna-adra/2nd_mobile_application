import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../services/common/document_loader.dart';
import '../../../../services/common/download_service.dart';
import '../../../../services/professional/resume_apply_service.dart';
import '../../../../utils/download_feedback.dart';
import '../../../../utils/toast.dart';
import '../../../employer/applicants/document_viewer_screen.dart';

const String _kFileFailed = 'The file could not be opened. Please try again.';
const String _kFallbackName = 'Resume.pdf';
const String _kPdfMime = 'application/pdf';

/// Hands the already fetched file bytes to the in-app PDF viewer.
class _BytesLoader implements DocumentLoader {
  const _BytesLoader(this.bytes);

  final Uint8List bytes;

  @override
  Future<Uint8List> load(String url) async => bytes;
}

/// View or download a customised resume ([versionId]) or the 2C resume (null).
/// The file is made on the spot (nothing is stored), so it is fetched first
/// (web: `handleTailoredFile`).
Future<void> handleApplyResumeFile(
  BuildContext context, {
  required ResumeApplyService service,
  required String? versionId,
  required bool save,
}) async {
  try {
    final file = await service.file(versionId: versionId);
    if (!context.mounted) return;
    final name = file.name.isEmpty ? _kFallbackName : file.name;
    if (save) {
      final result = await DownloadService.instance.download(
        context,
        bytes: file.bytes,
        name: name,
        mime: _kPdfMime,
      );
      if (result != null && context.mounted) {
        showDownloadSnackbar(context, result: result);
      }
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentViewerScreen(
          title: name,
          url: name.toLowerCase().endsWith('.pdf') ? name : '$name.pdf',
          loader: _BytesLoader(file.bytes),
        ),
      ),
    );
  } on Object {
    if (context.mounted) showToast(context, _kFileFailed);
  }
}
