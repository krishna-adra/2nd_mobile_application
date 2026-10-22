import 'dart:collection' show UnmodifiableListView;

import 'package:flutter/foundation.dart';

import '../../models/professional/event_chat_message.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/learning_service.dart';

const Duration kEventChatTypingDelay = Duration(seconds: 1);
const String kSkipAnswerText = 'Skip this question';
const String kEmptyAnswerMessage = 'Type your answer or tap Skip.';
const String _freeClosing =
    'Thank you — your answers are saved. Review session details and confirm your spot.';
const String _paidClosing =
    'Thank you — your answers are saved. Review session details and complete payment to register.';
const int _kFirstStep = 1;
const int _kLastStep = 3;

/// The registration chat of an event with questions (web: `canvas_messaging`
/// and `upload_chat_messages` in the learning event page). Navi asks one
/// question at a time; the answers are saved before the booking page opens.
class EventQuestionsStore extends ChangeNotifier {
  EventQuestionsStore(
    this._service, {
    required this.listingId,
    required this.slug,
    required this.questions,
    required this.isFree,
    this.typingDelay = kEventChatTypingDelay,
  });

  final LearningService _service;
  final int listingId;
  final String slug;
  final List<String> questions;
  final bool isFree;
  final Duration typingDelay;

  final List<EventChatMessage> _messages = [];
  int _asked = 0;
  bool _typing = false;
  bool _completed = false;
  bool _submitting = false;
  bool _disposed = false;
  String? _inputError;
  String? _submitError;

  List<EventChatMessage> get messages => UnmodifiableListView(_messages);
  bool get isTyping => _typing;
  bool get isCompleted => _completed;
  bool get isSubmitting => _submitting;
  String? get inputError => _inputError;
  String? get submitError => _submitError;
  bool get canAnswer => !_typing && !_completed && _asked > 0;

  /// Progress dots lit (web: `canvas_navi_dots`): 1, 2 or 3 when done.
  int get activeStep =>
      _completed ? _kLastStep : _asked.clamp(_kFirstStep, _kLastStep);

  String get _closing => isFree ? _freeClosing : _paidClosing;

  /// Shows the first question after the typing pause.
  Future<void> start() async {
    if (_asked > 0 || _typing || questions.isEmpty) return;
    await _askNext();
  }

  /// Records the user's reply to the open question and moves on.
  /// An empty reply is rejected with [inputError].
  Future<void> answer(String text) async {
    if (!canAnswer) return;
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _inputError = kEmptyAnswerMessage;
      notifyListeners();
      return;
    }
    await _reply(trimmed);
  }

  Future<void> skip() async {
    if (canAnswer) await _reply(kSkipAnswerText);
  }

  void clearInputError() {
    if (_inputError == null) return;
    _inputError = null;
    notifyListeners();
  }

  Future<void> _reply(String text) async {
    _inputError = null;
    _messages.add(EventChatMessage(fromUser: true, text: text));
    await _askNext();
  }

  Future<void> _askNext() async {
    _typing = true;
    notifyListeners();
    await Future<void>.delayed(typingDelay);
    if (_disposed) return;
    final index = _asked;
    final isClosing = index >= questions.length;
    _messages.add(
      EventChatMessage(
        fromUser: false,
        text: isClosing ? _closing : questions[index],
      ),
    );
    _asked = index + 1;
    _completed = isClosing;
    _typing = false;
    notifyListeners();
  }

  /// Saves the chat. Returns true when the booking page may open; on failure
  /// [submitError] holds the server message and the chat stays open.
  Future<bool> submit() async {
    if (!_completed || _submitting) return false;
    _submitting = true;
    _submitError = null;
    notifyListeners();
    try {
      await _service.storeChatAnswers(
        listingId: listingId,
        slug: slug,
        chats: [for (final m in _messages) m.toJson()],
      );
      return true;
    } on ApiException catch (e) {
      _submitError = e.message;
      return false;
    } finally {
      _submitting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
