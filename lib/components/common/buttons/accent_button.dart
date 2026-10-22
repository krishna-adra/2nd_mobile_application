import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 60;
const double _kSpinnerSize = 20;
const double _kPressedScale = 0.98;
const Duration _kPressDuration = Duration(milliseconds: 120);

/// The primary action: a 60px orange button with a centered label. While
/// [isLoading] it shows a spinner beside [loadingLabel] and ignores taps.
class AccentButton extends StatefulWidget {
  const AccentButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
    this.icon,
    this.leadingIcon,
    this.height = _kButtonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Text shown next to the spinner; defaults to [label].
  final String? loadingLabel;

  /// Optional icon after the label.
  final IconData? icon;

  /// Optional icon before the label (the employer "Post a job" button).
  final IconData? leadingIcon;

  /// Button height; the boards use 60 and 56.
  final double height;

  @override
  State<AccentButton> createState() => _AccentButtonState();
}

class _AccentButtonState extends State<AccentButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.isLoading
        ? (widget.loadingLabel ?? widget.label)
        : widget.label;
    return Semantics(
      button: true,
      enabled: _enabled,
      label: text,
      child: AnimatedScale(
        scale: _pressed && _enabled ? _kPressedScale : 1,
        duration: _kPressDuration,
        child: Material(
          color: widget.onPressed == null
              ? AppColors.action.withValues(alpha: 0.55)
              : AppColors.action,
          borderRadius: AppRadius.buttonRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _enabled ? widget.onPressed : null,
            onHighlightChanged: _setPressed,
            child: SizedBox(
              height: widget.height,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading) ...[
                    const _Spinner(),
                    const SizedBox(width: 12),
                  ],
                  if (widget.leadingIcon != null && !widget.isLoading) ...[
                    Icon(widget.leadingIcon, color: AppColors.white, size: 22),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.button,
                    ),
                  ),
                  if (widget.icon != null && !widget.isLoading) ...[
                    const SizedBox(width: 12),
                    Icon(widget.icon, color: AppColors.white, size: 20),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: _kSpinnerSize,
      height: _kSpinnerSize,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: AppColors.white,
        backgroundColor: Color(0x66FFFFFF),
      ),
    );
  }
}
