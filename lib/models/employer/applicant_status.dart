/// Where an applicant stands for one job (backend `application_status`).
enum ApplicantStatus {
  notReviewed('Not reviewed', 'not reviewed'),
  applied('Applied', 'applied'),
  shortlisted('Shortlisted', 'shortlisted'),
  rejected('Rejected', 'rejected'),
  contacted('Contacted', 'contacted'),
  hired('Hired', 'hired');

  const ApplicantStatus(this.label, this.requestValue);

  /// Shown on the status pill.
  final String label;

  /// Sent as `status` to `/update_application_status` (the web sends lower case).
  final String requestValue;

  /// Reads a backend value in any case; null for blank or 'Default'.
  static ApplicantStatus? parse(Object? raw) {
    final text = '${raw ?? ''}'.trim().toLowerCase();
    for (final status in values) {
      if (status.requestValue == text) return status;
    }
    return null;
  }
}
