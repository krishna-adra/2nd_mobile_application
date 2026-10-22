import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// Footer note on Home (web "moonlighting_info_banner").
class MoonlightingNote extends StatelessWidget {
  const MoonlightingNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExcludeSemantics(
          child: Icon(AppIcons.info, size: 16, color: AppColors.muted),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            '2nd Careers does not support or encourage moonlighting.',
            style: AppText.bodySmall.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}
