import 'applicant.dart';

/// Sort value for A-Z (the web's `asc`); anything else sorts Z-A.
const String kSortAscending = 'asc';

/// Name search and sort of the applicants list, done on the device like the web.
abstract final class ApplicantList {
  /// Keeps applicants whose first or last name contains [text] (ignoring case).
  static List<Applicant> search(List<Applicant> source, String text) {
    final query = text.trim().toLowerCase();
    if (query.isEmpty) return source;
    return source
        .where(
          (a) =>
              a.firstName.toLowerCase().contains(query) ||
              a.lastName.toLowerCase().contains(query),
        )
        .toList();
  }

  /// Orders by first name, A-Z for [kSortAscending] and Z-A otherwise.
  static List<Applicant> sorted(List<Applicant> source, String sort) {
    final copy = [...source];
    int byName(Applicant a, Applicant b) =>
        a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase());
    copy.sort(sort == kSortAscending ? byName : (a, b) => byName(b, a));
    return copy;
  }
}
