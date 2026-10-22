import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../services/professional/learning_service.dart';
import '../../../store/professional/event_questions_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../agents/chat_bubble.dart';
import '../agents/typing_dots.dart';
import 'event_questions_footer.dart';
import 'event_questions_header.dart';

const double _kSheetHeightFactor = 0.88;
const Duration _kScrollDuration = Duration(milliseconds: 250);

/// Opens the registration chat of an event with questions. Resolves to true
/// once the answers are saved and the booking page should open.
Future<bool> showEventQuestionsSheet(
  BuildContext context, {
  required int listingId,
  required String slug,
  required List<String> questions,
  required bool isFree,
}) async {
  final service = context.read<LearningService>();
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    builder: (_) => ChangeNotifierProvider(
      create: (_) => EventQuestionsStore(
        service,
        listingId: listingId,
        slug: slug,
        questions: questions,
        isFree: isFree,
      )..start(),
      child: const EventQuestionsChat(),
    ),
  );
  return saved ?? false;
}

/// The chat body; expects an [EventQuestionsStore] above it.
class EventQuestionsChat extends StatefulWidget {
  const EventQuestionsChat({super.key});

  @override
  State<EventQuestionsChat> createState() => _EventQuestionsChatState();
}

class _EventQuestionsChatState extends State<EventQuestionsChat> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  int _shownCount = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: _kScrollDuration,
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _handleSend(EventQuestionsStore store) async {
    final text = _controller.text;
    if (text.trim().isNotEmpty) _controller.clear();
    await store.answer(text);
  }

  Future<void> _handleSkip(EventQuestionsStore store) async {
    _controller.clear();
    await store.skip();
  }

  Future<void> _handleSubmit(EventQuestionsStore store) async {
    final saved = await store.submit();
    if (saved && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EventQuestionsStore>();
    final visible = store.messages.length + (store.isTyping ? 1 : 0);
    if (visible != _shownCount) {
      _shownCount = visible;
      _scrollToEnd();
    }
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * _kSheetHeightFactor,
        child: Column(
          children: [
            EventQuestionsHeader(
              activeStep: store.activeStep,
              onClose: () => Navigator.pop(context, false),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(AppSpacing.gutter),
                children: [
                  for (final m in store.messages) ...[
                    ChatBubble(text: m.text, fromUser: m.fromUser),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (store.isTyping) const ChatBubble(child: TypingDots()),
                ],
              ),
            ),
            EventQuestionsFooter(
              controller: _controller,
              isCompleted: store.isCompleted,
              canAnswer: store.canAnswer,
              isSubmitting: store.isSubmitting,
              isFree: store.isFree,
              inputError: store.inputError,
              submitError: store.submitError,
              onSend: () => _handleSend(store),
              onSkip: () => _handleSkip(store),
              onSubmit: () => _handleSubmit(store),
            ),
          ],
        ),
      ),
    );
  }
}
