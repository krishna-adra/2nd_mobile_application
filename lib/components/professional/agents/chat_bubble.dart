import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'navi_avatar.dart';

const double _kBigRadius = 18;
const double _kTailRadius = 6;
const double _kMaxWidthFactor = 0.78;
const double _kMaxBotWidth = 270;
const double _kMaxUserWidth = 260;

/// A chat message. Navi's sit on the left with its avatar; the user's are
/// orange and right-aligned. Pass [child] to replace the text (typing dots).
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    this.text = '',
    this.fromUser = false,
    this.child,
    this.userColor = AppColors.action,
  });

  final String text;
  final bool fromUser;
  final Widget? child;

  /// Fill of the user's bubble: orange for professionals, blue for employers.
  final Color userColor;

  @override
  Widget build(BuildContext context) {
    final maxWidth = (MediaQuery.sizeOf(context).width * _kMaxWidthFactor)
        .clamp(0.0, fromUser ? _kMaxUserWidth : _kMaxBotWidth);
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fromUser ? userColor : AppColors.white,
          border: fromUser ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(_kBigRadius),
            topRight: const Radius.circular(_kBigRadius),
            bottomLeft: Radius.circular(fromUser ? _kBigRadius : _kTailRadius),
            bottomRight: Radius.circular(fromUser ? _kTailRadius : _kBigRadius),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.sm,
          ),
          child:
              child ??
              Text(
                text,
                style: AppText.bodyMedium.copyWith(
                  color: fromUser ? AppColors.white : AppColors.ink,
                  fontWeight: fromUser ? FontWeight.w600 : FontWeight.w400,
                  height: 1.5,
                ),
              ),
        ),
      ),
    );

    if (fromUser) {
      return Align(alignment: Alignment.centerRight, child: content);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const NaviAvatar(),
        const SizedBox(width: 10),
        Flexible(child: content),
      ],
    );
  }
}
