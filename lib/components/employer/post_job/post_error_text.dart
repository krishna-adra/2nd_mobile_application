import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// The red message under a field, matching the error line of the shared fields.
class PostErrorText extends StatelessWidget {
  const PostErrorText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: AppText.bodySmall.copyWith(color: AppColors.error),
        ),
      ),
    );
  }
}
