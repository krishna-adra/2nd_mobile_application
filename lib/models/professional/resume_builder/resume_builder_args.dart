/// Arguments of the Resume Builder route (`AgentsRoutes.resumeBuilder`).
///
/// The Apply Job flow passes the job it came from: the builder then carries on
/// customising a resume for that job, and "Apply with this Customised Resume"
/// pops the screen with a [ResumeBuilderResult].
class ResumeBuilderArgs {
  const ResumeBuilderArgs({this.applyJobId = '', this.returnTo = ''});

  /// The job being applied for ("" when opened from the Agents tab).
  final String applyJobId;

  /// An app route to go back to; informational for the caller.
  final String returnTo;
}

/// What the builder pops with when the user taps "Apply with this Customised
/// Resume": the customised resume (version) to apply with and its job.
class ResumeBuilderResult {
  const ResumeBuilderResult({required this.versionId, required this.jobId});

  final String versionId;
  final String jobId;
}
