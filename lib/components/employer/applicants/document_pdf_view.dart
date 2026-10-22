import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kPageGap = AppSpacing.xs;

/// A PDF drawn from [bytes] with pinch-zoom, vertical scrolling and a
/// "Page X of Y" pill. [onError] is called when the file cannot be opened.
class DocumentPdfView extends StatefulWidget {
  const DocumentPdfView({super.key, required this.bytes, required this.onError});

  final Uint8List bytes;
  final VoidCallback onError;

  @override
  State<DocumentPdfView> createState() => _DocumentPdfViewState();
}

class _DocumentPdfViewState extends State<DocumentPdfView> {
  late final PdfControllerPinch _controller = PdfControllerPinch(
    document: PdfDocument.openData(widget.bytes),
  );
  int _pages = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleLoaded(PdfDocument document) =>
      setState(() => _pages = document.pagesCount);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PdfViewPinch(
          controller: _controller,
          padding: _kPageGap,
          onDocumentLoaded: _handleLoaded,
          onDocumentError: (_) => widget.onError(),
          backgroundDecoration: const BoxDecoration(color: AppColors.surface),
        ),
        if (_pages > 0)
          Positioned(
            bottom: AppSpacing.md,
            left: 0,
            right: 0,
            child: Center(
              child: ValueListenableBuilder<int>(
                valueListenable: _controller.pageListenable,
                builder: (_, page, _) => _PageIndicator(page: page, total: _pages),
              ),
            ),
          ),
      ],
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.scrim, borderRadius: AppRadius.pillRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Text('Page $page of $total', style: AppText.bodySmall.copyWith(color: AppColors.white, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}
