import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../models/common/document_kind.dart';
import '../../../public/app_icons.dart';
import '../../../services/common/document_loader.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/download_trigger.dart';
import '../../../utils/external_link.dart';
import '../../common/buttons/circle_icon_button.dart';
import 'applicants_page_header.dart';
import 'document_image_view.dart';
import 'document_pdf_view.dart';
import 'document_viewer_error.dart';
import 'document_viewer_skeleton.dart';

const String _kLoadFailed = 'The file could not be downloaded. Check your connection or open it in the browser.';
const String _kBroken = 'The file could not be read. Open it in the browser instead.';
const String _kNoPreview = 'This file type cannot be previewed in the app. Open it in the browser.';

/// Builds the PDF page; tests replace it because pdfx needs a device.
typedef DocumentPdfBuilder = Widget Function(BuildContext context, Uint8List bytes, VoidCallback onError);

Widget _defaultPdfBuilder(BuildContext context, Uint8List bytes, VoidCallback onError) =>
    DocumentPdfView(bytes: bytes, onError: onError);

enum _Phase { loading, ready, failed, unsupported }

/// Full-screen viewer for an applicant's resume or cover letter: PDFs scroll
/// and zoom with a page indicator, images show inline, any other file (or any
/// failure) offers "Open in browser" ([url] is the CDN address).
class DocumentViewerScreen extends StatefulWidget {
  const DocumentViewerScreen({
    super.key,
    required this.title,
    required this.url,
    this.loader = const HttpDocumentLoader(),
    this.pdfBuilder = _defaultPdfBuilder,
  });

  final String title;
  final String url;
  final DocumentLoader loader;
  final DocumentPdfBuilder pdfBuilder;

  /// Pushes the viewer; does nothing when [url] is null or empty.
  static Future<void> open(BuildContext context, {required String title, required String? url}) async {
    if (url == null || url.isEmpty) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DocumentViewerScreen(title: title, url: url)));
  }

  @override
  State<DocumentViewerScreen> createState() => _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends State<DocumentViewerScreen> {
  late final DocumentKind _kind = DocumentKind.of(widget.url);
  late _Phase _phase = _kind == DocumentKind.other ? _Phase.unsupported : _Phase.loading;
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_kind == DocumentKind.other) return;
    if (_phase != _Phase.loading) setState(() => _phase = _Phase.loading);
    try {
      final bytes = await widget.loader.load(widget.url);
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _phase = _Phase.ready;
      });
    } on Exception {
      if (mounted) setState(() => _phase = _Phase.failed);
    }
  }

  void _handleBroken() {
    if (mounted && _phase == _Phase.ready) setState(() => _phase = _Phase.failed);
  }

  void _handleOpenExternally() => openUrl(context, widget.url);

  Widget _body() {
    final bytes = _bytes;
    return switch (_phase) {
      _Phase.loading => const DocumentViewerSkeleton(),
      _Phase.ready when bytes != null => _kind == DocumentKind.pdf
          ? widget.pdfBuilder(context, bytes, _handleBroken)
          : DocumentImageView(bytes: bytes, onError: _handleBroken),
      _Phase.unsupported => DocumentViewerError(message: _kNoPreview, onOpenExternally: _handleOpenExternally),
      _ => DocumentViewerError(
        message: bytes == null ? _kLoadFailed : _kBroken,
        onOpenExternally: _handleOpenExternally,
        onRetry: bytes == null ? _load : null,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: ApplicantsPageHeader(
              title: widget.title,
              showBack: false,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DownloadTrigger(
                    url: widget.url,
                    builder: (context, state, start) => CircleIconButton(
                      icon: state.isBusy ? AppIcons.hourglass : AppIcons.download,
                      label: state.isBusy ? 'Downloading ${widget.title} ${state.percentLabel}' : 'Download ${widget.title}',
                      onPressed: state.isBusy ? () {} : start,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  CircleIconButton(icon: AppIcons.close, label: 'Close', onPressed: () => Navigator.maybePop(context)),
                ],
              ),
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }
}
