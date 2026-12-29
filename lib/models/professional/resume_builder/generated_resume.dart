import '../../common/json_read.dart';

/// The resume Navi generated, for the "2C Resume" tab of the profile (web
/// `/resume_agent/generated_resume`). [empty] when none was generated yet.
class GeneratedResume {
  const GeneratedResume({
    this.path = '',
    this.name = '',
    this.date = '',
    this.formats = const [],
    this.atsPending = false,
  });

  factory GeneratedResume.fromJson(Map<String, dynamic> json) {
    final formats = json['formats'];
    final ats = json['ats'];
    final summary = ats is Map ? ats['summary'] : null;
    return GeneratedResume(
      path: readString(json, 'generated_resume'),
      name: readString(json, 'generated_resume_name'),
      date: readString(json, 'generated_resume_date'),
      formats: formats is List
          ? formats.map((e) => e.toString()).toList()
          : const [],
      atsPending: summary is Map && summary['pending'] == true,
    );
  }

  static const empty = GeneratedResume();

  final String path;
  final String name;
  final String date;
  final List<String> formats;

  /// The last ATS checks still run in the background: ask again soon.
  final bool atsPending;

  bool get exists => path.isNotEmpty;

  /// "12 Dec 2026, 4:05 PM" -> "12 Dec 2026".
  String get dateLabel => date.split(',').first.trim();

  /// The formats on offer; PDF when the backend names none.
  List<String> get availableFormats =>
      formats.isEmpty ? const ['pdf'] : formats;

  /// Every format except PDF, which has the full-width button.
  List<String> get otherFormats =>
      availableFormats.where((f) => f != 'pdf').toList();

  bool get hasPlainText => availableFormats.contains('txt');
}
