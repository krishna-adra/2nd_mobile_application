import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/agents/chat_bubble.dart';
import '../../../components/professional/agents/chat_input_bar.dart';
import '../../../components/professional/agents/navi_header.dart';
import '../../../components/professional/agents/navi_message_parser.dart';
import '../../../components/professional/agents/navi_quick_replies.dart';
import '../../../components/professional/agents/typing_dots.dart';
import '../../../models/professional/chat_message.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../store/professional/chatbot_store.dart';
import '../../../store/common/user_store.dart';

const Duration _kScrollDuration = Duration(milliseconds: 200);
const double _kTimeIndent = 42;

/// Navi, the personal 2nd Careers guide. Back and the minimise button keep the
/// conversation going; the close button ends the session.
class NaviScreen extends StatefulWidget {
  const NaviScreen({
    super.key,
    this.userBubbleColor = AppColors.action,
    this.isStackedReplies = false,
    this.isSquareInput = true,
  });

  /// Fill of the user's messages (the employer board uses blue).
  final Color userBubbleColor;

  /// Quick replies one per line instead of flowing (employer board).
  final bool isStackedReplies;

  /// Bordered message field with radius 8 instead of a pill.
  final bool isSquareInput;

  @override
  State<NaviScreen> createState() => _NaviScreenState();
}

class _NaviScreenState extends State<NaviScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  int _lastCount = 0;

  String get _plan => context.read<UserStore>().summary?.pricingCategory ?? '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ChatbotStore>().open(plan: _plan);
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: _kScrollDuration,
        curve: Curves.easeOut,
      );
    });
  }

  void _handleSend(String text) {
    if (text.trim().isEmpty) return;
    context.read<ChatbotStore>().sendMessage(text, plan: _plan);
    _input.clear();
  }

  Future<void> _handleClose() async {
    final navigator = Navigator.of(context);
    await context.read<ChatbotStore>().close(plan: _plan);
    navigator.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ChatbotStore>();
    final messages = store.messages;
    final itemCount = messages.length + (store.isWaiting ? 1 : 0);
    if (itemCount != _lastCount) {
      _lastCount = itemCount;
      _scrollToEnd();
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          NaviHeader(
            onClose: _handleClose,
            onMinimize: () => Navigator.of(context).maybePop(),
          ),
          Expanded(child: _messageList(store, messages, itemCount)),
          _Footer(
            controller: _input,
            enabled: !store.isWaiting,
            onSend: () => _handleSend(_input.text),
            isSquare: widget.isSquareInput,
          ),
        ],
      ),
    );
  }

  Widget _messageList(
    ChatbotStore store,
    List<ChatMessage> messages,
    int itemCount,
  ) {
    final error = store.error;
    final lastBotIndex = messages.lastIndexWhere((m) => !m.fromUser);
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.all(AppSpacing.gutter),
      itemCount: itemCount + (error != null ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) {
        if (i >= itemCount) {
          return _ErrorLine(
            message: error!,
            onRetry: () => store.retry(plan: _plan),
          );
        }
        if (i == messages.length) return const ChatBubble(child: TypingDots());
        final message = messages[i];
        final parsed = parseNaviMessage(message.text);
        final isLatestBot = i == lastBotIndex && i == messages.length - 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatBubble(
              text: parsed.text,
              fromUser: message.fromUser,
              userColor: widget.userBubbleColor,
            ),
            if (isLatestBot && parsed.options.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              NaviQuickReplies(
                options: parsed.options,
                enabled: !store.isWaiting,
                onSelected: _handleSend,
                isStacked: widget.isStackedReplies,
              ),
            ],
            Padding(
              padding: EdgeInsets.only(
                top: AppSpacing.xs,
                left: message.fromUser ? 0 : _kTimeIndent,
              ),
              child: Align(
                alignment: message.fromUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Text(
                  message.time,
                  style: AppText.bodySmall.copyWith(height: 1.4),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.isSquare,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;
  final bool isSquare;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: ChatInputBar(
            controller: controller,
            hint: 'Type your message…',
            onSend: onSend,
            sendColor: AppColors.primary,
            isSquare: isSquare,
            enabled: enabled,
          ),
        ),
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: AppText.bodySmall.copyWith(color: AppColors.error),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
