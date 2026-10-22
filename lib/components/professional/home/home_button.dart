import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 46;
const double _kIconSize = 20;

/// Rounded-rectangle call to action used on Home cards (radius 12, height 46,
/// label centred). Defaults to the orange action colour; pass colours for the
/// tinted or white variants. The [icon] is optional and sits after the label.
class HomeButton extends StatelessWidget {
  const HomeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.background = AppColors.action,
    this.foreground = AppColors.white,
    this.height = _kButtonHeight,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color background;
  final Color foreground;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      minimumSize: Size.fromHeight(height),
      backgroundColor: background,
      foregroundColor: foreground,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
    );
    final text = Text(
      label,
      style: AppText.button.copyWith(
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
    );
    if (icon == null) {
      return FilledButton(onPressed: onPressed, style: style, child: text);
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: _kIconSize),
      iconAlignment: IconAlignment.end,
      label: text,
      style: style,
    );
  }
}
