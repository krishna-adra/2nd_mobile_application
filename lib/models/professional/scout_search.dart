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

/// Navi's reply from `/job_scout_chat`. [isComplete] means the search can run.
class ScoutChatTurn {
  const ScoutChatTurn({
    required this.message,
    required this.isComplete,
    required this.sessionId,
  });

  factory ScoutChatTurn.fromJson(Map<String, dynamic> json) => ScoutChatTurn(
    message: (json['message'] ?? '').toString(),
    isComplete: json['is_complete'] == true,
    sessionId: (json['session_id'] ?? '').toString(),
  );

  final String message;
  final bool isComplete;
  final String sessionId;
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
  const ScoutPollResult(this.outcome, {this.jobs = const []});

  final ScoutPollOutcome outcome;
  final List<ScoutJob> jobs;
}
