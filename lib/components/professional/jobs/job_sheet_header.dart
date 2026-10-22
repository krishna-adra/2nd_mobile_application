import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kCloseSize = 40;

/// Title row of a bottom sheet with an optional close button and trailing action.
class JobSheetHeader extends StatelessWidget {
  const JobSheetHeader({super.key, required this.title, this.trailing});

  final String title;

  /// Replaces the close button, e.g. a "Reset" link.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: AppText.titleLarge),
            ),
          ),
          trailing ??
              Material(
                color: AppColors.bg,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Close',
                  constraints: const BoxConstraints.tightFor(
                    width: _kCloseSize,
                    height: _kCloseSize,
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    AppIcons.close,
                    size: 22,
                    color: AppColors.ink,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
