import '../common/json_read.dart';

/// Marker the backend and web use for an unfinished job.
const String kPresent = 'Present';

/// A work experience entry. Dates are `YYYY-MM`; an empty [endDate] means current.
class Experience {
  const Experience({
    required this.id,
    required this.jobTitle,
    required this.companyName,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.description,
  });

  factory Experience.fromJson(Map<String, dynamic> json) => Experience(
    id: readInt(json, 'id'),
    jobTitle: readString(json, 'job_title'),
    companyName: readString(json, 'company_name'),
    location: readString(json, 'job_location'),
    startDate: readString(json, 'start_date'),
    endDate: readString(json, 'end_date'),
    description: readString(json, 'job_description').trim(),
  );

  final int id;
  final String jobTitle;
  final String companyName;
  final String location;
  final String startDate;
  final String endDate;
  final String description;

  bool get isCurrent =>
      endDate.isEmpty || endDate.toLowerCase() == kPresent.toLowerCase();

  /// "Mar 2020 – Present".
  String get period =>
      '${monthYear(startDate)} – ${isCurrent ? kPresent : monthYear(endDate)}';
}
