import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_chat_state.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import '../chat_bubble.dart';
import '../navi_avatar.dart';
import '../typing_dots.dart';
import 'resume_info_cards.dart';
import 'resume_option_chips.dart';
import 'tailor_card_context.dart';
import 'tailor_input_cards.dart';
import 'tailor_missing_cards.dart';
import 'tailor_simple_cards.dart';
import 'tailor_step_card.dart';

const double _kRadius = 18;

/// One bubble of the Resume Builder chat: the user's, Navi's loader, or
/// Navi's message with its option buttons and card (web `ChatBubble`).
class ResumeChatBubble extends StatelessWidget {
  const ResumeChatBubble({
    super.key,
    required this.message,
    required this.data,
    required this.isLatestMessage,
    required this.optionsEnabled,
    required this.onOption,
    required this.tailorContext,
    required this.isLatestPreview,
    required this.previewDisabled,
    required this.onFinish,
    required this.onKeepImproving,
    required this.onOpenPreview,
  });

  final ResumeChatMessage message;
  final ResumeBuilderJson data;
  final bool isLatestMessage;
  final bool optionsEnabled;
  final ValueChanged<String> onOption;
  final TailorCardContext tailorContext;
  final bool isLatestPreview;
  final bool previewDisabled;
  final VoidCallback onFinish;
  final VoidCallback onKeepImproving;
  final void Function(String path) onOpenPreview;

  @override
  Widget build(BuildContext context) {
    if (message.fromUser) return ChatBubble(text: message.text, fromUser: true);
    if (message.isLoader) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const NaviAvatar(),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: _decoration(),
              child: message.loaderText == null
                  ? const TypingDots()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TypingDots(),
                        const SizedBox(height: 6),
                        Text(message.loaderText!, style: AppText.bodySmall),
                      ],
                    ),
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NaviAvatar(),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: _decoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.text.isNotEmpty)
                  Text(
                    message.text,
                    style: AppText.bodyMedium.copyWith(height: 1.5),
                  ),
                if (message.card != null) _card(),
                if (message.options.isNotEmpty)
                  ResumeOptionChips(
                    key: ValueKey(
                      '${message.text}-${message.options.length}-$isLatestMessage',
                    ),
                    options: message.options,
                    multiple: message.multiple,
                    enabled: isLatestMessage && optionsEnabled,
                    onAnswer: onOption,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _decoration() => BoxDecoration(
    color: AppColors.white,
    border: Border.all(color: AppColors.border),
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(_kRadius),
      topRight: Radius.circular(_kRadius),
      bottomRight: Radius.circular(_kRadius),
      bottomLeft: Radius.circular(6),
    ),
  );

  Widget _card() {
    final card = message.card!;
    final ctx = tailorContext;
    return switch (card['type']) {
      'profile_check' => ProfileCheckCard(card: card),
      'resume_preview' => ResumePreviewCard(
        card: card,
        data: data,
        isLatest: isLatestPreview,
        disabled: previewDisabled,
        onFinish: onFinish,
        onKeepImproving: onKeepImproving,
        onOpenPreview: onOpenPreview,
      ),
      'tailor_source' => TailorSourceCard(card: card, ctx: ctx),
      'tailor_mismatch' => TailorMismatchCard(card: card, ctx: ctx),
      'tailor_choice' => TailorChoiceCard(card: card, ctx: ctx),
      'tailor_jobs' => TailorJobsCard(card: card, ctx: ctx),
      'tailor_job_search' => TailorJobSearchCard(ctx: ctx),
      'tailor_domain' => TailorDomainCard(card: card, ctx: ctx),
      'tailor_domain_gap' => TailorDomainGapCard(card: card, ctx: ctx),
      'tailor_step' => TailorStepCard(card: card, ctx: ctx),
      'tailored_resume' => TailoredResumeCard(card: card, ctx: ctx),
      'tailor_replace' => TailorReplaceCard(card: card, ctx: ctx),
      'tailor_cancelled' => TailorCancelledCard(ctx: ctx),
      'tailor_missing_sections' => TailorMissingSectionsCard(
        card: card,
        ctx: ctx,
      ),
      'tailor_missing_input' => TailorMissingInputCard(card: card, ctx: ctx),
      'tailor_missing_review' => TailorMissingReviewCard(card: card, ctx: ctx),
      _ => const SizedBox.shrink(),
    };
  }
}
