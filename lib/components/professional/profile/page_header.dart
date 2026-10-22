import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kTapTarget = 44;

/// Top bar of full pages: back arrow, title and optional trailing actions
/// (the 390px boards' white header). Pads for the status bar itself.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.background = AppColors.white,
  });

  final String title;
  final List<Widget> actions;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: () => Navigator.maybePop(context),
                constraints: const BoxConstraints.tightFor(
                  width: _kTapTarget,
                  height: _kTapTarget,
                ),
                icon: const Icon(AppIcons.back, color: AppColors.ink),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
