import 'scout_job.dart';

/// Daily run allowance from `/professional_job_recommendation_usage`.
class ScoutUsage {
  const ScoutUsage({required this.remaining, required this.resetAt});

  factory ScoutUsage.fromJson(Map<String, dynamic> json) => ScoutUsage(
    remaining: (json['remaining'] as num?)?.toInt() ?? 0,
    resetAt: (json['reset_at'] ?? '').toString(),
  );

  final int remaining;
  final String resetAt;
}

/// Jobs split by the chat's filters (web: `filtered_results` / `other_results`).
/// [isActive] is true when the backend sent either key, even an empty one.
class ScoutFilterResults {
  const ScoutFilterResults({
    this.isActive = false,
    this.filtered = const [],
    this.other = const [],
    this.chips = const [],
  });

  factory ScoutFilterResults.fromJson(Map<String, dynamic> json) {
    List<String> strings(Object? v) => v is List
        ? [for (final e in v) e.toString().trim()]
              .where((e) => e.isNotEmpty)
              .toList()
        : v is String && v.trim().isNotEmpty
        ? [v.trim()]
        : const [];
    return ScoutFilterResults(
      isActive:
          json.containsKey('filtered_results') ||
          json.containsKey('other_results'),
      filtered: ScoutJob.listFrom(json['filtered_results']),
      other: ScoutJob.listFrom(json['other_results']),
      // Same order as the web chips: work arrangement, employment type,
      // industries, seniority.
      chips: [
        ...strings(json['selected_work_arrangement']),
        ...strings(json['selected_employment_type']),
        ...strings(json['selected_industries']),
        ...strings(json['selected_seniority']),
      ],
    );
  }

  static const none = ScoutFilterResults();

  final bool isActive;
  final List<ScoutJob> filtered;
  final List<ScoutJob> other;

  /// Selected filter values shown as chips, seniority last.
  final List<String> chips;

  /// Jobs counted for the tab: the filtered ones, else the other ones.
  int get displayedCount =>
      filtered.isNotEmpty ? filtered.length : other.length;

  ScoutFilterResults mapJobs(ScoutJob Function(ScoutJob) f) =>
      ScoutFilterResults(
        isActive: isActive,
        filtered: filtered.map(f).toList(),
        other: other.map(f).toList(),
        chips: chips,
      );
}

/// Navi's reply from `/job_scout_chat`. [isComplete] means the search can run;
/// [isQueued] means the backend already queued it (web: `status === "queued"`).
class ScoutChatTurn {
  const ScoutChatTurn({
    required this.message,
    required this.isComplete,
    required this.sessionId,
    this.filters = ScoutFilterResults.none,
    this.chatCompleted = false,
    this.isQueued = false,
    this.searchId = '',
  });

  factory ScoutChatTurn.fromJson(Map<String, dynamic> json) => ScoutChatTurn(
    message: (json['message'] ?? '').toString(),
    isComplete: json['is_complete'] == true,
    sessionId: (json['session_id'] ?? '').toString(),
    filters: ScoutFilterResults.fromJson(json),
    chatCompleted: json['chat_completed'] == true,
    isQueued: json['status'] == 'queued',
    searchId: (json['search_id'] ?? '').toString(),
  );

  final String message;
  final bool isComplete;
  final String sessionId;
  final ScoutFilterResults filters;
  final bool chatCompleted;
  final bool isQueued;
  final String searchId;
}

/// Answer to starting a search: either the jobs right away, or a search id
/// to poll.
class ScoutSearchStart {
  const ScoutSearchStart({this.searchId = '', this.jobs});

  final String searchId;
  final List<ScoutJob>? jobs;
}

/// What a poll of an async search means for the caller.
enum ScoutPollOutcome { restart, pending, stopped, finished }

class ScoutPollResult {
  const ScoutPollResult(
    this.outcome, {
    this.jobs = const [],
    this.filters = ScoutFilterResults.none,
    this.jobRole = '',
    this.message = '',
  });

  final ScoutPollOutcome outcome;

  /// Final jobs, or the partial jobs while [outcome] is `pending`.
  final List<ScoutJob> jobs;
  final ScoutFilterResults filters;
  final String jobRole;

  /// Navi's closing message for a finished search.
  final String message;
}
