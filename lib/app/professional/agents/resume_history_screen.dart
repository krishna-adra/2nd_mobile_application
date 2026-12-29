import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/agents/resume/resume_button.dart';
import '../../../config/cdn_url.dart';
import '../../../models/professional/resume_builder/conversation_models.dart';
import '../../../services/api/api_exception.dart';
import '../../../store/professional/resume_builder_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../../utils/toast.dart';

/// "Previous conversations": every earlier chat with Navi (cleared ones too)
/// is kept. Read one, or continue it: the current chat is saved first and the
/// builder restores the chosen one. Pops with true after a reopen (web
/// `Resume_builder_history`).
class ResumeHistoryScreen extends StatefulWidget {
  const ResumeHistoryScreen({super.key});

  @override
  State<ResumeHistoryScreen> createState() => _ResumeHistoryScreenState();
}

class _ResumeHistoryScreenState extends State<ResumeHistoryScreen> {
  List<ResumeConversation>? _list;
  bool _failed = false;
  ({ResumeConversation conversation, List<ConversationMessage> messages})?
  _open;
  String _reopeningId = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final store = context.read<ResumeBuilderStore>();
    setState(() => _failed = false);
    try {
      final list = await store.conversations.list();
      if (mounted) setState(() => _list = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.message);
      setState(() {
        _list = const [];
        _failed = true;
      });
    }
  }

  Future<void> _view(ResumeConversation c) async {
    final store = context.read<ResumeBuilderStore>();
    try {
      final messages = await store.conversations.messages(c.sessionId);
      if (mounted)
        setState(() => _open = (conversation: c, messages: messages));
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.message);
    }
  }

  Future<void> _continue(String sessionId) async {
    setState(() => _reopeningId = sessionId);
    final ok = await context.read<ResumeBuilderStore>().reopen(sessionId);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _reopeningId = '');
    }
  }

  Widget _continueButton(String sessionId) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ResumeButton(
        label: 'Continue this conversation',
        isPrimary: true,
        isBusy: _reopeningId == sessionId,
        onPressed: _reopeningId.isNotEmpty ? null : () => _continue(sessionId),
      ),
      const SizedBox(height: 4),
      const Text(
        'Your current conversation will be saved here, and this one will open in the chat.',
        style: AppText.bodySmall,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Previous conversations'),
        leading: BackButton(
          onPressed: () {
            if (_open != null) {
              setState(() => _open = null);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    final open = _open;
    if (open != null) return _conversation(open.conversation, open.messages);
    final list = _list;
    if (list == null) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Text(
          _failed ? 'Could not load your previous conversations.' : 'No previous conversations yet. When you clear a chat or start a new one, the old one is kept here.',
          style: AppText.bodyMedium,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        const Text(
          'Every conversation is kept, including cleared ones. Your profile is shared by all of them.',
          style: AppText.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final c in list) _item(c),
      ],
    );
  }

  Widget _item(ResumeConversation c) => Container(
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(c.started, style: AppText.titleSmall),
            if (c.statusLabel.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(c.statusLabel, style: AppText.bodySmall),
              ),
          ],
        ),
        Text(
          'Last active ${c.lastActive} · ${c.messageCount} messages',
          style: AppText.bodySmall,
        ),
        if (c.summary.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(c.summary, style: AppText.bodyMedium),
          ),
        if (c.deletesOn.isNotEmpty)
          Text(
            'This chat is kept until ${c.deletesOn} (6 months from when it started).',
            style: AppText.bodySmall,
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [ResumeButton(label: 'View', onPressed: () => _view(c))],
        ),
        const SizedBox(height: 8),
        _continueButton(c.sessionId),
      ],
    ),
  );

  Widget _conversation(
    ResumeConversation c,
    List<ConversationMessage> messages,
  ) => ListView(
    padding: const EdgeInsets.all(AppSpacing.gutter),
    children: [
      Text('Conversation of ${c.started}', style: AppText.titleMedium),
      const SizedBox(height: 8),
      _continueButton(c.sessionId),
      const SizedBox(height: AppSpacing.md),
      for (final m in messages)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: m.isUser ? AppColors.primaryTint : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.isUser ? 'You' : 'Navi',
                style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(m.content, style: AppText.bodyMedium),
              if (m.cardLabel.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Wrap(
                    children: [
                      Text(m.cardLabel, style: AppText.bodySmall),
                      if (m.cardType == 'resume_preview' &&
                          m.cardPath.isNotEmpty) ...[
                        const Text(' · '),
                        InkWell(
                          onTap: () =>
                              openUrl(context, resolveCdnUrl(m.cardPath) ?? ''),
                          child: Text(
                            'Open preview',
                            style: AppText.bodySmall.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}
