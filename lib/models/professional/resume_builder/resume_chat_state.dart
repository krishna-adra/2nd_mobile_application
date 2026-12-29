import '../../common/json_read.dart';
import 'resume_agent_reply.dart';
import 'tailor_models.dart';

/// Other cards Navi shows in a message (besides the customising cards).
const List<String> _kOtherCardTypes = ['profile_check', 'resume_preview'];
const List<String> _kOptionInputTypes = [
  'choices',
  'multi_choices',
  'profile_check',
];
const List<String> _kWidgetInputTypes = [
  'month_year',
  'date_range',
  'pay_range',
];

/// Where the right-hand panel is: the live profile or the customised resume.
enum ResumePanelMode { profile, tailored }

/// One bubble of the chat: Navi's (with option buttons and a card), the
/// user's, or Navi's loader.
class ResumeChatMessage {
  const ResumeChatMessage({
    this.fromUser = false,
    this.text = '',
    this.card,
    this.options = const [],
    this.multiple = false,
    this.isLoader = false,
    this.loaderText,
  });

  const ResumeChatMessage.user(String text) : this(fromUser: true, text: text);

  const ResumeChatMessage.loader([String? loaderText])
    : this(isLoader: true, loaderText: loaderText);

  /// A message of the conversation the agent returns (web `chat_messages`).
  factory ResumeChatMessage.fromAgent(Map<String, dynamic> json) {
    final isUser = json['role'] == 'user';
    final card = json['card'];
    return ResumeChatMessage(
      fromUser: isUser,
      text: readString(json, 'content'),
      card: card is Map<String, dynamic> ? card : null,
      options: isUser ? const [] : optionsOf(_asMap(json['input'])).options,
      multiple: isUser ? false : optionsOf(_asMap(json['input'])).multiple,
    );
  }

  final bool fromUser;
  final String text;
  final Map<String, dynamic>? card;
  final List<String> options;
  final bool multiple;
  final bool isLoader;
  final String? loaderText;

  String? get cardType => card?['type'] as String?;

  ResumeChatMessage copyWith({
    Map<String, dynamic>? card,
    String? loaderText,
  }) => ResumeChatMessage(
    fromUser: fromUser,
    text: text,
    card: card ?? this.card,
    options: options,
    multiple: multiple,
    isLoader: isLoader,
    loaderText: loaderText ?? this.loaderText,
  );
}

Map<String, dynamic>? _asMap(Object? value) =>
    value is Map<String, dynamic> ? value : null;

/// The buttons shown under Navi's message: `choices`, `multi_choices` and the
/// profile check's own options. Empty when the input has none.
({List<String> options, bool multiple}) optionsOf(Map<String, dynamic>? input) {
  final type = input?['type'];
  final options = input?['options'];
  if (!_kOptionInputTypes.contains(type) ||
      options is! List ||
      options.isEmpty) {
    return (options: const [], multiple: false);
  }
  return (
    options: options.map((e) => e.toString()).toList(),
    multiple: type == 'multi_choices',
  );
}

/// The answer widget Navi waits on when it is not a set of options: a month /
/// year picker, a date range, a pay range, or a multi-select list.
Map<String, dynamic>? answerWidgetOf(Map<String, dynamic>? input) =>
    _kWidgetInputTypes.contains(input?['type']) ||
        input?['type'] == 'multi_choices'
    ? input
    : null;

const Object _keep = Object();

/// Everything the Resume Builder screen shows. Immutable: each step of the
/// conversation turns one state into the next with the functions below, which
/// mirror the web's `resume_builder_state.js`.
class ResumeChatState {
  const ResumeChatState({
    this.messages = const [],
    this.sessionId = '',
    this.needsStart = false,
    this.startOptions = const [],
    this.profile,
    this.profilePercentage = 0,
    this.percentageMissing = const [],
    this.missingSections = const [],
    this.unconfirmedCount = 0,
    this.progress,
    this.chatbotLoading = false,
    this.pendingInput,
    this.lastInput,
    this.templates = const [],
    this.template = 'classic',
    this.resumePrompt,
    this.endedSessionId,
    this.tailorView,
    this.panelMode = ResumePanelMode.profile,
    this.generatedResume = '',
    this.separateResume = false,
    this.compareOpen = false,
    this.profileOriginal,
  });

  final List<ResumeChatMessage> messages;
  final String sessionId;
  final bool needsStart;
  final List<ResumeStartOption> startOptions;
  final Map<String, dynamic>? profile;
  final int profilePercentage;
  final List<PercentageMissing> percentageMissing;
  final List<String> missingSections;
  final int unconfirmedCount;
  final ResumeProgress? progress;
  final bool chatbotLoading;
  final Map<String, dynamic>? pendingInput;
  final Map<String, dynamic>? lastInput;
  final List<ResumeTemplate> templates;
  final String template;
  final ResumePrompt? resumePrompt;
  final String? endedSessionId;
  final TailorView? tailorView;
  final ResumePanelMode panelMode;
  final String generatedResume;
  final bool separateResume;
  final bool compareOpen;

  /// The profile as saved on the Profile page: the "Before" side of Compare.
  final Map<String, dynamic>? profileOriginal;

  /// The profile exists and the start step is done.
  bool get hasStarted => profile != null && !needsStart;

  bool get isTailoredPanel =>
      panelMode == ResumePanelMode.tailored && tailorView != null;

  /// Index of Navi's latest message (-1 when none).
  int get latestNavi => messages.lastIndexWhere((m) => !m.fromUser);

  /// Index of the latest customising card (-1 when none).
  int get latestTailor => messages.lastIndexWhere((m) => isTailorCard(m.card));

  /// Index of the latest resume preview (only it keeps its buttons).
  int get latestPreview =>
      messages.lastIndexWhere((m) => m.cardType == 'resume_preview');

  Map<String, dynamic>? get latestTailorCard =>
      latestTailor >= 0 ? messages[latestTailor].card : null;

  /// A resume is being customised for a job: the profile progress bar hides.
  bool get isCustomising {
    final card = latestTailorCard;
    if (card == null) return false;
    return !['tailored_resume', 'tailor_cancelled'].contains(card['type']) &&
        card['stage'] != 'done';
  }

  /// Navi's option buttons work only on her last message and not while she is
  /// busy or asking "continue or start new?". [pasteOpen]: the paste box hides
  /// the start options.
  bool hasOptions({bool pasteOpen = false}) {
    final latest = latestNavi;
    final has = latest >= 0 && messages[latest].options.isNotEmpty;
    return (has || (needsStart && !pasteOpen)) &&
        !chatbotLoading &&
        resumePrompt == null;
  }

  ResumeChatState copyWith({
    List<ResumeChatMessage>? messages,
    String? sessionId,
    bool? needsStart,
    List<ResumeStartOption>? startOptions,
    Object? profile = _keep,
    int? profilePercentage,
    List<PercentageMissing>? percentageMissing,
    List<String>? missingSections,
    int? unconfirmedCount,
    Object? progress = _keep,
    bool? chatbotLoading,
    Object? pendingInput = _keep,
    Object? lastInput = _keep,
    List<ResumeTemplate>? templates,
    String? template,
    Object? resumePrompt = _keep,
    Object? endedSessionId = _keep,
    Object? tailorView = _keep,
    ResumePanelMode? panelMode,
    String? generatedResume,
    bool? separateResume,
    bool? compareOpen,
    Object? profileOriginal = _keep,
  }) => ResumeChatState(
    messages: messages ?? this.messages,
    sessionId: sessionId ?? this.sessionId,
    needsStart: needsStart ?? this.needsStart,
    startOptions: startOptions ?? this.startOptions,
    profile: identical(profile, _keep)
        ? this.profile
        : profile as Map<String, dynamic>?,
    profilePercentage: profilePercentage ?? this.profilePercentage,
    percentageMissing: percentageMissing ?? this.percentageMissing,
    missingSections: missingSections ?? this.missingSections,
    unconfirmedCount: unconfirmedCount ?? this.unconfirmedCount,
    progress: identical(progress, _keep)
        ? this.progress
        : progress as ResumeProgress?,
    chatbotLoading: chatbotLoading ?? this.chatbotLoading,
    pendingInput: identical(pendingInput, _keep)
        ? this.pendingInput
        : pendingInput as Map<String, dynamic>?,
    lastInput: identical(lastInput, _keep)
        ? this.lastInput
        : lastInput as Map<String, dynamic>?,
    templates: templates ?? this.templates,
    template: template ?? this.template,
    resumePrompt: identical(resumePrompt, _keep)
        ? this.resumePrompt
        : resumePrompt as ResumePrompt?,
    endedSessionId: identical(endedSessionId, _keep)
        ? this.endedSessionId
        : endedSessionId as String?,
    tailorView: identical(tailorView, _keep)
        ? this.tailorView
        : tailorView as TailorView?,
    panelMode: panelMode ?? this.panelMode,
    generatedResume: generatedResume ?? this.generatedResume,
    separateResume: separateResume ?? this.separateResume,
    compareOpen: compareOpen ?? this.compareOpen,
    profileOriginal: identical(profileOriginal, _keep)
        ? this.profileOriginal
        : profileOriginal as Map<String, dynamic>?,
  );

  // ---- Transitions (web `resume_builder_state.js`) -----------------------

  /// Applies the panel of a reply: the profile, its figures, and the progress
  /// bar when the reply has one (it is kept otherwise). No panel, no change.
  ResumeChatState withPanel(ResumePanel? panel) => panel == null
      ? this
      : copyWith(
          profile: panel.profile,
          profilePercentage: panel.percentage,
          percentageMissing: panel.percentageMissing,
          missingSections: panel.missingSections,
          unconfirmedCount: panel.unconfirmedCount,
          progress: panel.progress ?? progress,
        );

  /// The chat is waiting for the reply: shows Navi's loader (and the user's
  /// bubble). `init` / `clear` ([isReset]) keep the chat as it is.
  ResumeChatState requested({
    bool isReset = false,
    List<ResumeChatMessage> userBubble = const [],
  }) => copyWith(
    chatbotLoading: true,
    pendingInput: null,
    lastInput: pendingInput ?? lastInput,
    messages: isReset
        ? messages
        : [...messages, ...userBubble, const ResumeChatMessage.loader()],
  );

  /// Navi replied: `init` / `clear` restore the whole conversation, any
  /// other step appends one reply.
  ResumeChatState succeeded(ResumeAgentReply reply, {bool isReset = false}) {
    if (isReset) {
      final last = reply.messages.isEmpty ? null : reply.messages.last;
      return copyWith(
        sessionId: reply.sessionId,
        needsStart: reply.needsStart,
        startOptions: reply.startOptions,
        messages: reply.messages.map(ResumeChatMessage.fromAgent).toList(),
        templates: reply.templates.isEmpty ? templates : reply.templates,
        template: reply.template.isEmpty ? template : reply.template,
        pendingInput: last?['role'] == 'assistant'
            ? answerWidgetOf(_asMap(last?['input']))
            : null,
        resumePrompt: reply.resumePrompt,
        endedSessionId: reply.endedSessionId,
        tailorView: null,
        panelMode: ResumePanelMode.profile,
      ).withPanel(reply.panel);
    }
    final input = reply.input;
    final type = input?['type'];
    final card =
        type is String &&
            (_kOtherCardTypes.contains(type) || kTailorCardTypes.contains(type))
        ? input
        : null;
    final options = optionsOf(input);
    return copyWith(
      needsStart: false,
      resumePrompt: null,
      endedSessionId: null,
      sessionId: reply.sessionId.isEmpty ? sessionId : reply.sessionId,
      messages: [
        ...messages.where((m) => !m.isLoader),
        ResumeChatMessage(
          text: reply.message,
          card: card,
          options: options.options,
          multiple: options.multiple,
        ),
      ],
      pendingInput: answerWidgetOf(input),
    ).withPanel(reply.panel);
  }

  /// The request finished (success or not): drops the loader and, after a
  /// failure, restores what Navi was waiting on.
  ResumeChatState finished({
    bool isSuccess = false,
    String flag = '',
    bool hasUserBubble = false,
  }) {
    final next = messages.where((m) => !m.isLoader).toList();
    // A failed start (e.g. an unreadable resume) leaves no user bubble behind.
    if (!isSuccess && flag == 'start' && hasUserBubble && next.isNotEmpty) {
      next.removeLast();
    }
    return copyWith(
      chatbotLoading: false,
      messages: next,
      pendingInput: isSuccess ? pendingInput : lastInput,
      lastInput: null,
    );
  }

  /// "Finish and download" created the resume: the chat shows "Your resume is
  /// ready". Any other status leaves the chat as it is.
  ResumeChatState completed({
    required String status,
    Map<String, dynamic>? data,
  }) {
    if (status != 'done') return this;
    final card = _asMap(data?['card']);
    final options = optionsOf(card);
    return copyWith(
      generatedResume: readString(data ?? const {}, 'generated_resume'),
      separateResume: data?['separate_resume'] == true,
      messages: [
        ...messages,
        ResumeChatMessage(
          text: readString(data ?? const {}, 'message'),
          card: card,
          options: options.options,
          multiple: options.multiple,
        ),
      ],
      pendingInput: answerWidgetOf(card),
    ).withPanel(data == null ? null : ResumePanel.fromJson(data));
  }

  // ---- Customise chat ------------------------------------------------------

  /// A customising request is running: the user's bubble and Navi's loader.
  ResumeChatState tailorRequested({
    String displayMessage = '',
    String? loaderText,
  }) => copyWith(
    chatbotLoading: true,
    pendingInput: null,
    messages: [
      ...messages,
      if (displayMessage.isNotEmpty) ResumeChatMessage.user(displayMessage),
      ResumeChatMessage.loader(loaderText),
    ],
  );

  /// The request ended: drops the loader and adds Navi's reply. A failed step
  /// ([reply] null) takes the user's bubble back.
  ResumeChatState tailorFinished(TailorReply? reply) {
    final next = messages.where((m) => !m.isLoader).toList();
    if (reply == null && next.isNotEmpty && next.last.fromUser) {
      next.removeLast();
    }
    final view = reply?.view;
    return copyWith(
      chatbotLoading: false,
      messages: reply == null
          ? next
          : [...next, ResumeChatMessage(text: reply.message, card: reply.card)],
      tailorView: view ?? tailorView,
      panelMode: view != null ? ResumePanelMode.tailored : panelMode,
    );
  }

  /// Sets the text of the loader (after a few seconds: "Navi is thinking...").
  ResumeChatState withLoaderText(String text) {
    if (messages.isEmpty || !messages.last.isLoader) return this;
    return copyWith(
      messages: [
        ...messages.sublist(0, messages.length - 1),
        messages.last.copyWith(loaderText: text),
      ],
    );
  }
}
