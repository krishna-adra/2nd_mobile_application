import '../common/picked_document.dart';
import 'interview_message.dart';

/// What the employer filled in to invite an applicant to interview.
class InterviewInvite {
  const InterviewInvite({
    required this.jobId,
    required this.professionalId,
    required this.email,
    required this.subject,
    required this.message,
    required this.schedule,
    this.meetingUrl = '',
    this.attachments = const [],
  });

  final String jobId;
  final String professionalId;
  final String email;
  final String subject;

  /// Plain text; sent as HTML (see [InterviewMessage.toHtml]).
  final String message;
  final InviteSchedule schedule;
  final String meetingUrl;
  final List<PickedDocument> attachments;
}
