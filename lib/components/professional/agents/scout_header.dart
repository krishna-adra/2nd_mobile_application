import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';

const double _kButtonSize = 44;

/// White top bar of the Job Scout pages: back arrow, title, optional Beta
/// pill and an optional trailing widget (the overflow menu).
class ScoutHeader extends StatelessWidget {
  const ScoutHeader({
    super.key,
    this.title = '2C Job Scout',
    this.showBeta = true,
    this.trailing,
  });

  final String title;
  final bool showBeta;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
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
              Semantics(
                button: true,
                label: 'Back',
                child: InkResponse(
                  radius: _kButtonSize / 2,
                  onTap: () => Navigator.maybePop(context),
                  child: const SizedBox(
                    width: _kButtonSize,
                    height: _kButtonSize,
                    child: Icon(AppIcons.back, size: 22, color: AppColors.ink),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppText.titleMedium),
                ),
              ),
              if (showBeta)
                const MetaPill(label: 'Beta', background: AppColors.border),
              trailing ?? const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
