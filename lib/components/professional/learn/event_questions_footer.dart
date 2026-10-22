import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../agents/chat_input_bar.dart';
import 'bottom_action_bar.dart';

const String _kHint = 'Type your answer...';
const double _kSkipHeight = 44;

/// Bottom of the registration chat: the answer field with Skip while
/// questions remain, then the confirm / book button once the chat is done.
class EventQuestionsFooter extends StatelessWidget {
  const EventQuestionsFooter({
    super.key,
    required this.controller,
    required this.isCompleted,
    required this.canAnswer,
    required this.isSubmitting,
    required this.isFree,
    required this.inputError,
    required this.submitError,
    required this.onSend,
    required this.onSkip,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool isCompleted;
  final bool canAnswer;
  final bool isSubmitting;
  final bool isFree;
  final String? inputError;
  final String? submitError;
  final VoidCallback onSend;
  final VoidCallback onSkip;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    if (isCompleted) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (submitError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                submitError!,
                textAlign: TextAlign.center,
                style: AppText.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
          BottomActionBar(
            label: isFree ? 'Confirm registration' : 'Book & pay',
            onPressed: onSubmit,
            isLoading: isSubmitting,
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (inputError != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Text(
                  inputError!,
                  style: AppText.bodySmall.copyWith(color: AppColors.error),
                ),
              ),
            ),
          ChatInputBar(
            controller: controller,
            hint: _kHint,
            onSend: onSend,
            sendColor: AppColors.action,
            enabled: canAnswer,
            hasError: inputError != null,
            isSquare: true,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: canAnswer ? onSkip : null,
              style: TextButton.styleFrom(
                minimumSize: const Size(_kSkipHeight, _kSkipHeight),
              ),
              child: Text(
                'Skip',
                style: AppText.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
