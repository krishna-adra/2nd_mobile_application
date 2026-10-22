import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// "Job title: Chief Financial Officer", the line under an Invited or Best fit
/// page header.
class OutreachJobTitle extends StatelessWidget {
  const OutreachJobTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final style = AppText.labelLarge.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.subtle,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Job title:',
            style: style.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          TextSpan(text: ' $title'),
        ],
      ),
      style: style,
    );
  }
}
