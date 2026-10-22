import 'dart:collection' show UnmodifiableListView;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../models/professional/chat_message.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/chatbot_service.dart';

const int _kSessionIdMin = 1000000000;

/// `Random.nextInt` accepts at most 2^32; this keeps ids at 10 digits.
const int _kSessionIdSpan = 2000000000;
const String _kTimeFormat = 'hh:mm a';

/// Navi's conversation (web: `store/chatbot_store`). A session starts when the
/// chat is opened and ends when it is closed.
class ChatbotStore extends ChangeNotifier {
  ChatbotStore(this._service);

  final ChatbotService _service;

  final List<ChatMessage> _messages = [];
  int? _sessionId;
  bool _waiting = false;
  String? _error;
  ({String flag, String message})? _failed;

  List<ChatMessage> get messages => UnmodifiableListView(_messages);
  bool get isWaiting => _waiting;
  bool get hasSession => _sessionId != null;
  String? get error => _error;

  String get _now =>
      DateFormat(_kTimeFormat).format(DateTime.now()).toUpperCase();

  /// Starts a session and shows Navi's greeting. [plan] is the user's pricing category.
  Future<void> open({required String plan}) async {
    if (_waiting || (_sessionId != null && _messages.isNotEmpty)) return;
    _sessionId ??= _kSessionIdMin + Random().nextInt(_kSessionIdSpan);
    await _exchange(flag: 'init', plan: plan);
  }

  Future<void> sendMessage(String text, {required String plan}) async {
    final message = text.trim();
    if (message.isEmpty || _waiting || _sessionId == null) return;
    _messages.add(ChatMessage(text: message, fromUser: true, time: _now));
    await _exchange(flag: 'step', message: message, plan: plan);
  }

  /// Repeats the call that last failed (the greeting or a message).
  Future<void> retry({required String plan}) async {
    final failed = _failed;
    if (failed == null || _waiting) return;
    _failed = null;
    await _exchange(flag: failed.flag, message: failed.message, plan: plan);
  }

  /// Ends the session. Local state resets first; telling the server is best effort.
  Future<void> close({required String plan}) async {
    final sessionId = _sessionId;
    _messages.clear();
    _sessionId = null;
    _waiting = false;
    _error = null;
    _failed = null;
    notifyListeners();
    if (sessionId == null) return;
    try {
      await _service.send(flag: 'close', sessionId: sessionId, plan: plan);
    } on ApiException {
      // The chat is already closed on screen; a failed goodbye needs no retry.
    }
  }

  Future<void> _exchange({
    required String flag,
    String message = '',
    required String plan,
  }) async {
    _waiting = true;
    _error = null;
    notifyListeners();
    try {
      final reply = await _service.send(
        flag: flag,
        sessionId: _sessionId!,
        message: message,
        plan: plan,
      );
      if (_sessionId == null) return;
      _messages.add(ChatMessage(text: reply, fromUser: false, time: _now));
    } on ApiException catch (e) {
      _error = e.message;
      _failed = (flag: flag, message: message);
    } finally {
      _waiting = false;
      notifyListeners();
    }
  }
}
