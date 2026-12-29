import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_agent_reply.dart';
import '../../../../models/professional/resume_builder/resume_chat_state.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'navi_answer_input.dart';
import 'resume_button.dart';
import 'resume_chat_bubble.dart';
import 'tailor_card_context.dart';

const Duration _kScroll = Duration(milliseconds: 200);

/// The conversation with Navi: bubbles, the "welcome back" choices, the
/// answer widget and the start options (web `ResumeChatMessages`).
class ResumeChatView extends StatefulWidget {
  const ResumeChatView({
    super.key,
    required this.state,
    required this.data,
    required this.isCompleting,
    required this.isChoosing,
    required this.isReopening,
    required this.pasteOpen,
    required this.ctxFor,
    required this.onAnswer,
    required this.onFinish,
    required this.onKeepImproving,
    required this.onOpenPreview,
    required this.onResumeChoice,
    required this.onStartOption,
    required this.onUndo,
    required this.onHistory,
  });

  final ResumeChatState state;
  final ResumeBuilderJson data;
  final bool isCompleting;
  final bool isChoosing;
  final bool isReopening;
  final bool pasteOpen;
  final TailorCardContext Function(Map<String, dynamic>? card, bool isLatest)
  ctxFor;
  final ValueChanged<String> onAnswer;
  final VoidCallback onFinish;
  final VoidCallback onKeepImproving;
  final void Function(String path) onOpenPreview;
  final ValueChanged<ResumePromptOption> onResumeChoice;
  final void Function(ResumeStartOption option) onStartOption;
  final VoidCallback onUndo;
  final VoidCallback onHistory;

  @override
  State<ResumeChatView> createState() => _ResumeChatViewState();
}

class _ResumeChatViewState extends State<ResumeChatView> {
  final ScrollController _scroll = ScrollController();
  int _lastCount = -1;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: _kScroll,
        curve: Curves.easeOut,
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final messages = s.messages;
    final latestNavi = s.latestNavi;
    final latestTailor = s.latestTailor;
    final latestPreview = s.latestPreview;
    final hasOptions = s.hasOptions(pasteOpen: widget.pasteOpen);
    final prompt = s.resumePrompt;
    final showAnswer =
        s.pendingInput != null &&
        !s.chatbotLoading &&
        !s.needsStart &&
        prompt == null;
    final showStart = s.needsStart && !s.chatbotLoading && !widget.pasteOpen;
    final count =
        messages.length +
        (prompt != null ? 1 : 0) +
        (showAnswer ? 1 : 0) +
        (showStart ? 1 : 0);
    if (count != _lastCount) {
      _lastCount = count;
      _scrollToEnd();
    }
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        for (var i = 0; i < messages.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ResumeChatBubble(
              message: messages[i],
              data: widget.data,
              isLatestMessage: i == latestNavi,
              optionsEnabled: hasOptions && !s.chatbotLoading,
              onOption: widget.onAnswer,
              tailorContext: widget.ctxFor(messages[i].card, i == latestTailor),
              isLatestPreview: i == latestPreview,
              previewDisabled:
                  i == latestPreview &&
                  (s.chatbotLoading || widget.isCompleting),
              onFinish: widget.onFinish,
              onKeepImproving: widget.onKeepImproving,
              onOpenPreview: widget.onOpenPreview,
            ),
          ),
        if (prompt != null && !s.chatbotLoading)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ResumeChatBubble(
              message: ResumeChatMessage(
                text: prompt.message,
                options: [for (final o in prompt.options) o.label],
              ),
              data: widget.data,
              isLatestMessage: true,
              optionsEnabled: !widget.isChoosing,
              onOption: (label) {
                final option = prompt.options
                    .where((o) => o.label == label)
                    .firstOrNull;
                if (option != null) widget.onResumeChoice(option);
              },
              tailorContext: widget.ctxFor(null, false),
              isLatestPreview: false,
              previewDisabled: true,
              onFinish: () {},
              onKeepImproving: () {},
              onOpenPreview: widget.onOpenPreview,
            ),
          ),
        if (showAnswer)
          NaviAnswerInput(
            key: ValueKey(messages.length),
            input: s.pendingInput!,
            data: widget.data,
            onAnswer: widget.onAnswer,
            disabled: s.chatbotLoading,
          ),
        if (showStart) ..._start(s),
      ],
    );
  }

  List<Widget> _start(ResumeChatState s) => [
    if (s.endedSessionId != null)
      Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Your previous conversation is saved.',
              style: AppText.bodyMedium,
            ),
            TextButton(
              onPressed: widget.isReopening ? null : widget.onUndo,
              child: const Text('Undo'),
            ),
            TextButton(
              onPressed: widget.onHistory,
              child: const Text('Previous conversations'),
            ),
          ],
        ),
      ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in s.startOptions)
          ResumeButton(
            label: option.label,
            onPressed: () => widget.onStartOption(option),
          ),
      ],
    ),
    const SizedBox(height: AppSpacing.sm),
    Text(widget.data.startTip, style: AppText.bodySmall),
  ];
}
