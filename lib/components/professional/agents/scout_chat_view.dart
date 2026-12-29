import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../store/professional/scout_store.dart';
import '../../../utils/scout_message_html.dart';
import 'chat_bubble.dart';
import 'scout_option_buttons.dart';
import 'typing_dots.dart';

const Duration _kScrollDuration = Duration(milliseconds: 200);

/// The "Chat" tab body: Navi's conversation, a typing bubble while it answers,
/// and a retry line when the last call failed.
class ScoutChatView extends StatefulWidget {
  const ScoutChatView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  State<ScoutChatView> createState() => _ScoutChatViewState();
}

class _ScoutChatViewState extends State<ScoutChatView> {
  final ScrollController _controller = ScrollController();
  int _lastCount = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) return;
      _controller.animateTo(
        _controller.position.maxScrollExtent,
        duration: _kScrollDuration,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ScoutStore>();
    final messages = store.messages;
    final itemCount = messages.length + (store.isBotTyping ? 1 : 0);
    if (itemCount != _lastCount) {
      _lastCount = itemCount;
      _scrollToEnd();
    }
    final error = store.error;
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: _controller,
            padding: const EdgeInsets.all(AppSpacing.gutter),
            itemCount: itemCount,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) {
              if (i == messages.length) {
                return const ChatBubble(child: TypingDots());
              }
              final message = messages[i];
              if (message.fromUser) {
                return ChatBubble(
                  text: message.text.replaceAll(r'\n', '\n'),
                  fromUser: true,
                );
              }
              final parsed = parseScoutMessage(message.text);
              final isLast = i == messages.length - 1;
              final isMulti = isScoutMultiSelect(message.text);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (parsed.paragraphs.isNotEmpty)
                    ChatBubble(text: parsed.paragraphs.join('\n\n')),
                  if (isLast && parsed.options.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    ScoutOptionButtons(
                      options: parsed.options,
                      isMulti: isMulti,
                      selected: store.selectedOptions,
                      enabled: !store.isBotTyping && !store.isSearching,
                      onTap: (option) => isMulti
                          ? store.toggleOption(option.value)
                          : store.selectOption(option.value),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    error,
                    style: AppText.bodySmall.copyWith(color: AppColors.error),
                  ),
                ),
                TextButton(
                  onPressed: widget.onRetry,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
