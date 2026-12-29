import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/common/picked_document.dart';
import '../../models/professional/resume_builder/resume_agent_reply.dart';
import '../../models/professional/resume_builder/resume_chat_state.dart';
import '../../models/professional/resume_builder/resume_compare.dart';
import '../../models/professional/resume_builder/tailor_models.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/resume_builder_service.dart';
import '../../services/professional/resume_conversations_service.dart';
import '../../services/professional/resume_tailor_service.dart';
import 'resume_tailor_actions.dart';

const Duration _kThinkingAfter = Duration(seconds: 4);
const Duration _kStillThinkingAfter = Duration(seconds: 20);
const String _kThinking = 'Navi is thinking…';
const String _kStillThinking =
    'Navi is still working on this. Thank you for waiting…';
const String _kFailed = 'Something went wrong. Please try again.';

/// The backup Compare needs for a customised resume: the profile and the
/// customised resume as they were when it became ready.
class TailorBackup {
  const TailorBackup({
    required this.versionKey,
    required this.profile,
    required this.view,
    required this.isKept,
  });

  final String versionKey;
  final Map<String, dynamic>? profile;
  final TailorView? view;
  final bool isKept;
}

/// Navi, the resume builder: the chat, the live profile, Finish and the
/// customised resume (web: the 2c_agent/resume_builder page and its hooks).
class ResumeBuilderStore extends ChangeNotifier {
  ResumeBuilderStore(this.builder, this.conversations, this.tailorService) {
    tailor = ResumeTailorActions(this);
  }

  final ResumeBuilderService builder;
  final ResumeConversationsService conversations;
  final ResumeTailorService tailorService;
  late final ResumeTailorActions tailor;

  ResumeChatState _state = const ResumeChatState();
  TailorBackup? _backup;
  String? _toast;
  bool _isCompleting = false;
  bool _isReopening = false;
  bool _isChoosing = false;
  bool _isSaving = false;
  bool _isOffline = false;
  bool _disposed = false;

  /// The job the user came from (Apply Now), if any.
  String applyJob = '';
  String returnTo = '';

  ResumeChatState get state => _state;
  bool get isCompleting => _isCompleting;
  bool get isReopening => _isReopening;
  bool get isChoosing => _isChoosing;
  bool get isSaving => _isSaving;
  bool get isOffline => _isOffline;

  /// The Compare backup of the customised resume on screen, or null.
  TailorBackup? get tailorBackup {
    final key = _state.tailorView?.versionKey;
    return _backup != null && _backup!.versionKey == key ? _backup : null;
  }

  /// A message for the screen to show once (a toast), then forget.
  String? takeToast() {
    final t = _toast;
    _toast = null;
    return t;
  }

  /// Sets the state and tells the screen. Used by [ResumeTailorActions].
  void update(ResumeChatState Function(ResumeChatState) change) {
    if (_disposed) return;
    _state = change(_state);
    _syncBackup();
    notifyListeners();
  }

  /// Shows what the user typed and a reply of Navi's without asking the
  /// agent (a typed message that belongs to an on-screen step).
  void sayLocal(String userMessage, String reply) => update(
    (s) => s.copyWith(
      messages: [
        ...s.messages,
        ResumeChatMessage.user(userMessage),
        ResumeChatMessage(text: reply),
      ],
    ),
  );

  void toast(String message) {
    _toast = message;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // ---- Open ----------------------------------------------------------------

  /// Opens the page: Navi's `init`, and the saved profile for Compare.
  Future<void> open({String applyJob = '', String returnTo = ''}) async {
    this.applyJob = applyJob;
    this.returnTo = returnTo;
    unawaited(builder.track('opened', {'from_apply': applyJob.isNotEmpty}));
    unawaited(_loadOriginalProfile());
    await _agent({'flag': 'init'});
    _restoreTailorPanel();
  }

  Future<void> _loadOriginalProfile() async {
    try {
      final data = await builder.profileDashboard();
      update(
        (s) => s.copyWith(profileOriginal: originalProfileFromDashboard(data)),
      );
    } on Object {
      // Compare stays unavailable
    }
  }

  /// Reloaded page: brings back the customised resume of the latest card.
  void _restoreTailorPanel() {
    final card = _state.latestTailorCard;
    final version = card?['version_id']?.toString();
    if (version == null || version.isEmpty) return;
    if (_state.tailorView?.versionKey == version) return;
    unawaited(() async {
      final view = await tailorService.view(version);
      if (view == null) return;
      update(
        (s) =>
            s.copyWith(tailorView: view, panelMode: ResumePanelMode.tailored),
      );
    }());
  }

  // ---- Chat ----------------------------------------------------------------

  Future<void> _agent(
    Map<String, dynamic> payload, {
    String displayMessage = '',
    PickedDocument? file,
  }) async {
    final flag = file != null ? 'start' : (payload['flag'] as String? ?? '');
    final isReset = flag == 'init' || flag == 'clear';
    final bubble = displayMessage.isEmpty
        ? const <ResumeChatMessage>[]
        : [ResumeChatMessage.user(displayMessage)];
    update((s) => s.requested(isReset: isReset, userBubble: bubble));
    final t1 = Timer(
      _kThinkingAfter,
      () => update((s) => s.withLoaderText(_kThinking)),
    );
    final t2 = Timer(
      _kStillThinkingAfter,
      () => update((s) => s.withLoaderText(_kStillThinking)),
    );
    ResumeAgentReply? reply;
    try {
      reply = await builder.agent(payload, file: file);
      _isOffline = false;
    } on ApiException catch (e) {
      if (isNetworkError(e)) _isOffline = true;
      toast(e.message.isEmpty ? _kFailed : e.message);
    } finally {
      t1.cancel();
      t2.cancel();
      final r = reply;
      update(
        (s) => (r == null ? s : s.succeeded(r, isReset: isReset)).finished(
          isSuccess: r != null,
          flag: flag,
          hasUserBubble: bubble.isNotEmpty,
        ),
      );
    }
  }

  /// Sends a typed or chosen answer to Navi.
  Future<void> send(String message) {
    final text = message.trim();
    if (text.isEmpty || _state.chatbotLoading) return Future.value();
    return _agent({'flag': 'step', 'msg': text}, displayMessage: text);
  }

  Future<void> startExistingProfile(String label) {
    unawaited(builder.track('start_option', {'option': 'existing_profile'}));
    return _agent({
      'flag': 'start',
      'mode': 'existing_profile',
    }, displayMessage: label);
  }

  Future<void> startPaste(String text) {
    final trimmed = text.trim();
    final preview = trimmed
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .take(2)
        .join(' – ');
    unawaited(builder.track('start_option', {'option': 'paste'}));
    return _agent({
      'flag': 'start',
      'mode': 'paste',
      'text': trimmed,
    }, displayMessage: '$preview …');
  }

  Future<void> startUpload(PickedDocument file) {
    unawaited(
      builder.track('start_option', {
        'option': 'upload',
        'file_type': file.name.split('.').last.toLowerCase(),
      }),
    );
    return _agent(
      {'flag': 'start'},
      displayMessage: 'Uploaded ${file.name}',
      file: file,
    );
  }

  /// Starts a new conversation (this one is kept in Previous chats).
  Future<void> clear() {
    unawaited(builder.track('clear', _exitStep()));
    update((s) => s.copyWith(compareOpen: false));
    applyJob = '';
    returnTo = '';
    return _agent({'flag': 'clear'});
  }

  Map<String, dynamic> _exitStep() {
    final p = _state.progress;
    return {
      'step': p != null && !p.isDone ? p.steps[p.current] : '',
      'percentage': _state.profilePercentage,
      'started': !_state.needsStart,
    };
  }

  // ---- Welcome back / history -----------------------------------------------

  /// "Continue" or "Start new" after a long break. Returns the option so the
  /// screen can run what it asks next (finish, or a message for Navi).
  Future<void> chooseResume(ResumePromptOption option) async {
    _isChoosing = true;
    notifyListeners();
    try {
      final reply = await conversations.resumeChoice(option.choice);
      if (reply.messages.isEmpty) {
        update((s) => s.copyWith(resumePrompt: null));
      } else {
        update((s) => s.succeeded(reply, isReset: true));
      }
      if (option.send.isNotEmpty) unawaited(send(option.send));
    } on ApiException catch (e) {
      toast(e.message);
    } finally {
      _isChoosing = false;
      notifyListeners();
    }
  }

  /// Continues an earlier conversation (also Undo after Clear).
  Future<bool> reopen(String sessionId) async {
    _isReopening = true;
    notifyListeners();
    try {
      final reply = await conversations.reopen(sessionId);
      update((s) => s.succeeded(reply, isReset: true));
      return true;
    } on ApiException catch (e) {
      toast(e.message);
      return false;
    } finally {
      _isReopening = false;
      notifyListeners();
    }
  }

  Future<void> undoEnd() async {
    final id = _state.endedSessionId;
    if (id == null) return;
    await reopen(id);
  }

  // ---- Panel ---------------------------------------------------------------

  void showPanel(ResumePanelMode mode) =>
      update((s) => s.copyWith(panelMode: mode));

  void toggleCompare() {
    if (!_state.compareOpen) {
      unawaited(
        builder.track('compare', {
          'panel': _state.panelMode == ResumePanelMode.tailored
              ? 'tailored'
              : 'profile',
        }),
      );
    }
    update((s) => s.copyWith(compareOpen: !s.compareOpen));
  }

  /// Saves a profile edit (or "Keep original" restore). Null on success, else
  /// the message to show.
  Future<String?> saveProfile(Map<String, dynamic> params) async {
    _isSaving = true;
    notifyListeners();
    try {
      final panel = await builder.updateProfile(params);
      update((s) => s.withPanel(panel));
      await _afterTailoredSave();
      return null;
    } on ApiException catch (e) {
      return e.message.isEmpty ? _kFailed : e.message;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// A save from the customised resume tab fixes the backup (what the resume
  /// was before the first edit) and fetches the customised view again.
  Future<void> _afterTailoredSave() async {
    final key = _state.tailorView?.versionKey;
    if (key == null || key.isEmpty) return;
    final kept = _backup;
    if (!(kept != null && kept.versionKey == key && kept.isKept)) {
      _backup = TailorBackup(
        versionKey: key,
        profile: kept?.profile ?? _state.profile,
        view: kept?.view ?? _state.tailorView,
        isKept: true,
      );
    }
    final view = await tailorService.view(key);
    if (view != null) update((s) => s.copyWith(tailorView: view));
  }

  /// Backup for Compare: follows the profile and the customised resume until
  /// the customised resume is ready, then it is kept (edits after that show
  /// as changes against it).
  void _syncBackup() {
    final view = _state.tailorView;
    final profile = _state.profile;
    if (view == null || profile == null) return;
    final b = _backup;
    if (b != null && b.versionKey == view.versionKey && b.isKept) return;
    _backup = TailorBackup(
      versionKey: view.versionKey,
      profile: profile,
      view: view,
      isKept: view.isDone || view.current.isEmpty,
    );
  }

  // ---- Finish ----------------------------------------------------------------

  /// Saves the chosen look.
  Future<bool> saveTemplate(String template) async {
    _isSaving = true;
    notifyListeners();
    try {
      await builder.setTemplate(template);
      unawaited(builder.track('template_selected', {'template': template}));
      update((s) => s.copyWith(template: template));
      return true;
    } on ApiException catch (e) {
      toast(e.message);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Creates the resume. Returns `done`, `needs_confirmation` or `error`.
  Future<String> complete(Map<String, dynamic> params) async {
    if (_isCompleting) return 'error';
    _isCompleting = true;
    notifyListeners();
    var status = 'error';
    try {
      final result = await builder.complete(params);
      status = result.status;
      update((s) => s.completed(status: status, data: result.data));
    } on ApiException catch (e) {
      toast(e.message.isEmpty ? _kFailed : e.message);
    } finally {
      _isCompleting = false;
      notifyListeners();
    }
    return status;
  }

  void trackFinish() => unawaited(builder.track('finish_clicked', _exitStep()));
  void trackEvent(String event, [Map<String, dynamic>? props]) =>
      unawaited(builder.track(event, props));

  /// First name and last name for the default file name.
  String get defaultFileName {
    final profile = _state.profile;
    final base = [profile?['first_name'], profile?['last_name']]
        .where((v) => v != null && v.toString().isNotEmpty)
        .join('_')
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    return '${base.isEmpty ? '' : '${base}_'}Resume';
  }
}
