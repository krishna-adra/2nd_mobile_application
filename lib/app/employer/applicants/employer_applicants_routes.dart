import 'package:flutter/widgets.dart';

import '../../../models/employer/applicant_route_args.dart';
import '../employer_routes.dart';
import 'applicant_detail_screen.dart';
import 'best_fit_screen.dart';
import 'invite_interview_screen.dart';
import 'invite_sent_screen.dart';
import 'invited_applicants_screen.dart';

/// Route names owned by Employer Applicants, besides the shared ones in
/// [EmployerRoutes] (detail, best fit, invited).
abstract final class ApplicantsRoutes {
  /// Schedule-the-interview form for the applicant open in `ApplicantDetailStore`.
  static const inviteInterview = '/employer-applicant-invite';

  /// Confirmation after the invitation was sent. Arguments: [InviteSentArgs].
  static const inviteSent = '/employer-applicant-invite-sent';
}

/// Routes owned by Employer Applicants (applicant detail, invited, best fit,
/// interview invitation). Returns null when [settings] is not one of them.
Widget? buildEmployerApplicantsRoute(RouteSettings settings) {
  final args = settings.arguments;
  return switch (settings.name) {
    EmployerRoutes.applicantDetail when args is ApplicantDetailArgs =>
      ApplicantDetailScreen(args: args),
    EmployerRoutes.invitedApplicants when args is ApplicantJobArgs =>
      InvitedApplicantsScreen(args: args),
    EmployerRoutes.bestFitApplicants when args is ApplicantJobArgs =>
      BestFitScreen(args: args),
    ApplicantsRoutes.inviteInterview => const InviteInterviewScreen(),
    ApplicantsRoutes.inviteSent when args is InviteSentArgs => InviteSentScreen(
      args: args,
    ),
    _ => null,
  };
}
