import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';

const double _kTapSize = 44;

/// Save-only bookmark: outlined to save; once saved it is filled, orange and
/// disabled (the web never un-saves from a card).
class JobSaveButton extends StatelessWidget {
  const JobSaveButton({
    super.key,
    required this.isSaved,
    required this.onPressed,
  });

  final bool isSaved;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isSaved ? 'Saved' : 'Save job',
      constraints: const BoxConstraints.tightFor(
        width: _kTapSize,
        height: _kTapSize,
      ),
      onPressed: isSaved ? null : onPressed,
      icon: Icon(
        isSaved ? AppIcons.bookmark : AppIcons.bookmarkOutline,
        size: 22,
        color: isSaved ? AppColors.action : AppColors.muted,
      ),
    );
  }
}
