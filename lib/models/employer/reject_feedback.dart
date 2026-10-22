/// What the web puts between the reason and the extra message of a rejection.
const String kRejectFeedbackSeparator = '#####';

/// Builds the `feedback` sent when an applicant is rejected: the chosen
/// reason, then the optional message after [kRejectFeedbackSeparator].
String composeRejectFeedback({required String reason, String message = ''}) {
  final text = message.trim();
  if (reason.isEmpty) return '';
  return text.isEmpty ? reason : '$reason$kRejectFeedbackSeparator$text';
}
