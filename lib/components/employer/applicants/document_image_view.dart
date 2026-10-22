import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';

const double _kMaxZoom = 5;

/// An image document drawn inline, pinch-zoomable and pannable.
class DocumentImageView extends StatelessWidget {
  const DocumentImageView({super.key, required this.bytes, required this.onError});

  final Uint8List bytes;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: InteractiveViewer(
        maxScale: _kMaxZoom,
        child: Center(
          child: Image.memory(
            bytes,
            fit: BoxFit.contain,
            semanticLabel: 'Document preview',
            errorBuilder: (_, _, _) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onError());
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
