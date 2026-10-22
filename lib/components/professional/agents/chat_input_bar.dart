import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kFieldHeight = 50;

/// Rounded message field with a round send button, shared by Navi and Job Scout.
/// [sendColor] differs per chat (blue in Navi, orange in Job Scout).
class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSend,
    required this.sendColor,
    this.enabled = true,
    this.readOnly = false,
    this.hasError = false,
    this.sendIcon = AppIcons.send,
    this.sendLabel = 'Send',
    this.isBusy = false,
    this.isSquare = false,
  });

  final TextEditingController controller;
  final String hint;
  final VoidCallback onSend;
  final Color sendColor;
  final bool enabled;
  final bool readOnly;
  final bool hasError;
  final IconData sendIcon;
  final String sendLabel;
  final bool isBusy;

  /// Navi style: white field with a 1px border and radius 8 instead of a pill.
  final bool isSquare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: _kFieldHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSquare ? AppColors.white : AppColors.surface,
              borderRadius: BorderRadius.circular(
                isSquare ? AppRadius.field : _kFieldHeight / 2,
              ),
              border: hasError
                  ? Border.all(color: AppColors.error)
                  : (isSquare
                        ? Border.all(color: AppColors.borderStrong)
                        : null),
            ),
            child: TextField(
              controller: controller,
              enabled: enabled,
              readOnly: readOnly,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              style: AppText.bodyLarge,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppText.bodyLarge.copyWith(color: AppColors.faint),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: sendLabel,
          enabled: enabled && !isBusy,
          child: Material(
            color: enabled ? sendColor : sendColor.withValues(alpha: 0.5),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: enabled && !isBusy ? onSend : null,
              child: SizedBox(
                width: _kFieldHeight,
                height: _kFieldHeight,
                child: isBusy
                    ? const Padding(
                        padding: EdgeInsets.all(15),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.white,
                        ),
                      )
                    : Icon(sendIcon, size: 22, color: AppColors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
