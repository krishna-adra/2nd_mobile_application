import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kHeaderButton = 44;

/// White top bar of a detail page: back arrow, title and optional trailing action.
class SubPageHeader extends StatelessWidget {
  const SubPageHeader({
    super.key,
    required this.title,
    this.trailing,
    this.background = AppColors.white,
  });

  final String title;
  final Widget? trailing;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: background,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xxs,
            AppSpacing.sm,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                constraints: const BoxConstraints.tightFor(
                  width: _kHeaderButton,
                  height: _kHeaderButton,
                ),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(AppIcons.back, color: AppColors.ink),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppText.titleMedium),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
