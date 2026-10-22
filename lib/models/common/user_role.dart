/// The two roles the app serves. [headerValue] is what the backend expects in
/// the `x-role` header (web: `get_role_from_path`).
enum UserRole {
  professional('professional'),
  employer('employer');

  const UserRole(this.headerValue);

  final String headerValue;

  /// Folder under `assets/mock/` holding this role's fixtures; empty for the
  /// professional role, whose fixtures sit at the top level.
  String get mockFolder => this == professional ? '' : '$headerValue/';

  /// Maps a backend `user_role`; as in the web login, employer sub-admins and
  /// recruiters all count as employers. Anything else is a professional.
  static UserRole fromBackend(String? role) =>
      _employerPattern.hasMatch(role ?? '') ? employer : professional;

  /// Reads a persisted [headerValue]; unknown or missing values fall back to professional.
  static UserRole fromStored(String? value) =>
      value == employer.headerValue ? employer : professional;

  static final RegExp _employerPattern = RegExp(
    'employer|employer_sub_admin|recruiter',
  );
}
