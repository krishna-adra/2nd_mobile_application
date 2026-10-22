/// Where a job post is in its life; [apiValue] is what the backend takes as
/// `job_status` (web: `employer_json.job_status` and the card footer options).
enum HomeJobStatus {
  opened('opened', 'Open'),
  closed('closed', 'Closed'),
  paused('paused', 'Paused');

  const HomeJobStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// Closed posts cannot change status (the web shows a disabled button).
  bool get canChange => this != closed;

  /// Reads any spelling ("closed", "Closed", "Open", "opened").
  static HomeJobStatus fromApi(String value) {
    final lower = value.trim().toLowerCase();
    return values.firstWhere(
      (s) => s.apiValue == lower || s.label.toLowerCase() == lower,
      orElse: () => opened,
    );
  }
}
