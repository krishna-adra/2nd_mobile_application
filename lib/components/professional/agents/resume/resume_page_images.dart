import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../config/cdn_url.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';

/// Bytes of a `data:` URI image, or null when [source] is not one.
Uint8List? dataUriBytes(String source) {
  if (!source.startsWith('data:')) return null;
  final comma = source.indexOf(',');
  if (comma < 0) return null;
  try {
    return base64Decode(source.substring(comma + 1));
  } on FormatException {
    return null;
  }
}

/// One resume page image: a `data:` URI (the user's own preview) or an
/// address. Shows [fallback] when it cannot be drawn.
class ResumeImage extends StatelessWidget {
  const ResumeImage({
    super.key,
    required this.source,
    required this.label,
    this.fallback,
  });

  final String source;
  final String label;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final bytes = dataUriBytes(source);
    final url = bytes == null ? resolveCdnUrl(source) : null;
    final failed =
        fallback ??
        Container(
          padding: const EdgeInsets.all(16),
          alignment: Alignment.center,
          color: AppColors.surface,
          child: const Text(
            'Preview not available right now.',
            style: AppText.bodySmall,
          ),
        );
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.fitWidth,
        semanticLabel: label,
        errorBuilder: (_, _, _) => failed,
      );
    }
    if (url == null) return failed;
    return Image.network(
      url,
      fit: BoxFit.fitWidth,
      semanticLabel: label,
      errorBuilder: (_, _, _) => failed,
    );
  }
}

/// The pages of a finished customised resume, one under the other.
class ResumePageImages extends StatelessWidget {
  const ResumePageImages({
    super.key,
    required this.images,
    required this.label,
  });

  final List<String> images;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < images.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
            ),
            child: ResumeImage(
              source: images[i],
              label: '$label, page ${i + 1}',
            ),
          ),
        ),
    ],
  );
}
