import '../../common/json_read.dart';

Map<String, dynamic>? _asMap(Object? value) =>
    value is Map<String, dynamic> ? value : null;

List<String> _strings(Object? value) =>
    (value is List ? value : const []).map((e) => e.toString()).toList();

/// "Step 2 of 7: Education" bar data (web `ResumeProgress`).
class ResumeProgress {
  const ResumeProgress({
    required this.steps,
    required this.current,
    required this.detail,
  });

  factory ResumeProgress.fromJson(Map<String, dynamic> json) => ResumeProgress(
    steps: _strings(json['steps']),
    current: readInt(json, 'current'),
    detail: readString(json, 'detail'),
  );

  final List<String> steps;
  final int current;
  final String detail;

  bool get isDone => current >= steps.length;

  /// "Step 2 of 7: Education", or "Your resume is ready" at the end.
  String get label => isDone
      ? 'Your resume is ready'
      : 'Step ${current + 1} of ${steps.length}: ${steps[current]}';

  /// Extra line ("Role 2 of 5"); empty once done.
  String get shownDetail => isDone ? '' : detail;
}

/// One thing missing from the profile percentage ("About +10%").
class PercentageMissing {
  const PercentageMissing({required this.label, required this.points});

  factory PercentageMissing.fromJson(Map<String, dynamic> json) =>
      PercentageMissing(
        label: readString(json, 'label'),
        points: readInt(json, 'points'),
      );

  final String label;
  final int points;
}

/// The right-hand profile of an agent reply with its progress figures
/// (web `panel_state`).
class ResumePanel {
  const ResumePanel({
    required this.profile,
    required this.percentage,
    required this.percentageMissing,
    required this.missingSections,
    required this.unconfirmedCount,
    this.progress,
  });

  /// Null when the reply has no `profile` (web `panel_state` gives `{}`).
  static ResumePanel? fromJson(Map<String, dynamic>? json) {
    final profile = _asMap(json?['profile']);
    if (json == null || profile == null) return null;
    final progress = _asMap(json['progress']);
    return ResumePanel(
      profile: profile,
      percentage: readInt(json, 'profile_percentage'),
      percentageMissing: readList(json['percentage_missing'])
          .map(PercentageMissing.fromJson)
          .toList(),
      missingSections: _strings(json['missing_sections']),
      unconfirmedCount: readInt(json, 'unconfirmed_count'),
      progress: progress == null ? null : ResumeProgress.fromJson(progress),
    );
  }

  final Map<String, dynamic> profile;
  final int percentage;
  final List<PercentageMissing> percentageMissing;
  final List<String> missingSections;
  final int unconfirmedCount;
  final ResumeProgress? progress;
}

/// A way to begin: upload, existing profile or paste.
class ResumeStartOption {
  const ResumeStartOption({required this.mode, required this.label});

  factory ResumeStartOption.fromJson(Map<String, dynamic> json) =>
      ResumeStartOption(
        mode: readString(json, 'mode'),
        label: readString(json, 'label'),
      );

  final String mode;
  final String label;
}

/// One resume look (template) the user can pick.
class ResumeTemplate {
  const ResumeTemplate({
    required this.key,
    required this.name,
    required this.description,
  });

  /// Null when the entry has no `key` (the web filters those out).
  static ResumeTemplate? fromJson(Map<String, dynamic> json) {
    final key = readString(json, 'key');
    if (key.isEmpty) return null;
    return ResumeTemplate(
      key: key,
      name: readString(json, 'name').isEmpty ? key : readString(json, 'name'),
      description: readString(json, 'description'),
    );
  }

  final String key;
  final String name;
  final String description;
}

/// The user's own resume drawn in one look (first page, and all pages).
class ResumeLookPreview {
  const ResumeLookPreview({
    required this.key,
    required this.image,
    required this.images,
    required this.pages,
  });

  factory ResumeLookPreview.fromJson(Map<String, dynamic> json) =>
      ResumeLookPreview(
        key: readString(json, 'key'),
        image: readString(json, 'image'),
        images: _strings(json['images']),
        pages: readInt(json, 'pages'),
      );

  final String key;

  /// A data URI or an address; empty when the backend sent none.
  final String image;
  final List<String> images;
  final int pages;
}

/// One answer of "Welcome back" (continue the earlier chat or start new).
class ResumePromptOption {
  const ResumePromptOption({
    required this.label,
    required this.choice,
    required this.action,
    required this.send,
  });

  factory ResumePromptOption.fromJson(Map<String, dynamic> json) =>
      ResumePromptOption(
        label: readString(json, 'label'),
        choice: readString(json, 'choice'),
        action: readString(json, 'action'),
        send: readString(json, 'send'),
      );

  final String label;

  /// `continue` or `new`.
  final String choice;

  /// `finish` starts Finish and download after continuing.
  final String action;

  /// A message to send Navi after continuing.
  final String send;
}

class ResumePrompt {
  const ResumePrompt({required this.message, required this.options});

  static ResumePrompt? fromJson(Object? json) {
    final map = _asMap(json);
    if (map == null) return null;
    return ResumePrompt(
      message: readString(map, 'message'),
      options: readList(map['options'])
          .map(ResumePromptOption.fromJson)
          .toList(),
    );
  }

  final String message;
  final List<ResumePromptOption> options;
}

/// A reply of the resume builder agent (init, clear, start, step, reopen,
/// resume choice). `messages` is the whole conversation for init/clear/reopen.
class ResumeAgentReply {
  const ResumeAgentReply({
    required this.sessionId,
    required this.needsStart,
    required this.startOptions,
    required this.messages,
    required this.templates,
    required this.template,
    required this.message,
    required this.input,
    required this.resumePrompt,
    required this.endedSessionId,
    required this.panel,
    required this.raw,
  });

  factory ResumeAgentReply.fromJson(Map<String, dynamic> json) =>
      ResumeAgentReply(
        sessionId: readString(json, 'session_id'),
        needsStart: json['needs_start'] == true,
        startOptions: readList(json['start_options'])
            .map(ResumeStartOption.fromJson)
            .toList(),
        messages: readList(json['messages']),
        templates: readList(json['templates'])
            .map(ResumeTemplate.fromJson)
            .whereType<ResumeTemplate>()
            .toList(),
        template: readString(json, 'template'),
        message: readString(json, 'message'),
        input: _asMap(json['input']),
        resumePrompt: ResumePrompt.fromJson(json['resume_prompt']),
        endedSessionId: json['ended_session_id']?.toString(),
        panel: ResumePanel.fromJson(json),
        raw: json,
      );

  final String sessionId;
  final bool needsStart;
  final List<ResumeStartOption> startOptions;

  /// Raw `{role, content, card, input}` items of the conversation.
  final List<Map<String, dynamic>> messages;
  final List<ResumeTemplate> templates;
  final String template;
  final String message;

  /// What Navi waits on: options, a date picker, a card.
  final Map<String, dynamic>? input;
  final ResumePrompt? resumePrompt;
  final String? endedSessionId;
  final ResumePanel? panel;
  final Map<String, dynamic> raw;
}
