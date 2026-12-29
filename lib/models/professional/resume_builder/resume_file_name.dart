String _clean(String text) => text
    .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
    .replaceAll(RegExp(r'^_+|_+$'), '');

/// File name as Name_Resume_Job_Title, so a customised resume is told apart
/// from the main one ("Priya_Sharma_Resume_Product_Manager"). [base] is the
/// default name ("Priya_Sharma_Resume").
String tailoredFileName(String base, String title) {
  final name = _clean(base)
      .replaceFirst(RegExp(r'_?Resume$', caseSensitive: false), '');
  var job = _clean(title);
  if (job.length > 40)
    job = job.substring(0, 40).replaceAll(RegExp(r'_+$'), '');
  return [name, 'Resume', job].where((p) => p.isNotEmpty).join('_');
}
