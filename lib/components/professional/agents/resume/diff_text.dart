import 'package:flutter/material.dart';

import '../../../../models/professional/resume_builder/resume_compare.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';

/// Compare view text: the text with the new words highlighted and the words
/// that are gone struck out. Without an [original] it is plain text (web
/// `DiffText`).
class DiffText extends StatelessWidget {
  const DiffText({super.key, required this.text, this.original, this.style});

  final String text;

  /// The same text before the change; null shows [text] as it is.
  final String? original;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? AppText.bodyMedium;
    final spans = diffSpans(text, original, base);
    if (spans == null) return Text(text, style: base);
    return RichText(
      text: TextSpan(style: base, children: spans),
    );
  }
}

/// The spans for [text] against [original], or null when it is plain text
/// (no original, or nothing differs).
List<InlineSpan>? diffSpans(String text, String? original, TextStyle base) {
  if (original == null) return null;
  final groups = groupDiffParts(diffWords(original, text));
  if (groups.every((g) => g.kind == DiffKind.same)) return null;
  return [
    for (final g in groups)
      switch (g.kind) {
        DiffKind.added => TextSpan(
          text: g.text,
          style: base.copyWith(
            backgroundColor: AppColors.successTint,
            color: AppColors.success,
            fontWeight: FontWeight.w700,
          ),
        ),
        DiffKind.removed => TextSpan(
          text: g.text,
          style: base.copyWith(
            decoration: TextDecoration.lineThrough,
            color: AppColors.error,
          ),
        ),
        DiffKind.same => TextSpan(text: g.text),
      },
  ];
}
