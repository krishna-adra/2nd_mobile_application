/// Arguments of `EmployerRoutes.applicantDetail`.
class ApplicantDetailArgs {
  const ApplicantDetailArgs({
    required this.jobId,
    required this.professionalId,
  });

  final String jobId;
  final String professionalId;
}

/// Arguments of the Invited and Best fit pages: the job they list for.
class ApplicantJobArgs {
  const ApplicantJobArgs({required this.jobId, required this.jobTitle});

  final String jobId;
  final String jobTitle;
}

/// Arguments of the "Invitation sent" page: what was sent, for the summary card.
class InviteSentArgs {
  const InviteSentArgs({
    required this.applicantName,
    required this.email,
    required this.subject,
    required this.schedulingLabel,
    required this.attachmentCount,
  });

  final String applicantName;
  final String email;
  final String subject;
  final String schedulingLabel;
  final int attachmentCount;
}
