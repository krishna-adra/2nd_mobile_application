import 'dart:convert';

import 'package:excel/excel.dart';

import '../models/professional/scout_job.dart';

const String kScoutSheetName = 'Career Copilot Jobs';
const String kScoutXlsxMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
const int _kColumnPadding = 2;
final RegExp _unsafeFileChars = RegExp(r'[\/:*?"<>|\x00-\x1f]');

/// A generated workbook: file [name] and its [bytes].
class ScoutWorkbook {
  const ScoutWorkbook({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;
}

/// File name the web uses for a past search: `<job role>_<date>.xlsx`.
String scoutXlsxName({required String jobRole, required String date}) {
  final base = '${jobRole}_$date'.replaceAll(_unsafeFileChars, '-').trim();
  return '${base == '_' ? 'career_2C_agent_jobs' : base}.xlsx';
}

/// Column headers: the fields of the first job, in backend order (web:
/// `Object.keys(jobs[0])`).
List<String> scoutXlsxHeaders(
  List<ScoutJob> jobs, {
  Set<String> omit = const {},
}) => jobs.isEmpty
    ? const []
    : jobs.first.raw.keys.where((k) => !omit.contains(k)).toList();

CellValue _cell(Object? value) => switch (value) {
  null => TextCellValue(''),
  final bool b => BoolCellValue(b),
  final int i => IntCellValue(i),
  final double d => DoubleCellValue(d),
  final String s => TextCellValue(s),
  _ => TextCellValue(jsonEncode(value)),
};

String _text(Object? value) => switch (value) {
  null => '',
  final String s => s,
  num _ || bool _ => '$value',
  _ => jsonEncode(value),
};

/// Builds the same workbook as the web's `json_to_sheet` export: one sheet
/// ([kScoutSheetName]) with a header row of field names, a row per job and
/// column widths fitted to the longest value; [omit] drops fields (the Job
/// Scout page leaves out `id` and `feedback`). Returns null when [jobs] is empty.
ScoutWorkbook? buildScoutWorkbook({
  required List<ScoutJob> jobs,
  required String fileName,
  Set<String> omit = const {},
}) {
  if (jobs.isEmpty) return null;
  final headers = scoutXlsxHeaders(jobs, omit: omit);
  final excel = Excel.createExcel();
  final defaultName = excel.getDefaultSheet() ?? 'Sheet1';
  excel.rename(defaultName, kScoutSheetName);
  final sheet = excel[kScoutSheetName];
  sheet.appendRow([for (final h in headers) TextCellValue(h)]);
  for (final job in jobs) {
    sheet.appendRow([for (final h in headers) _cell(job.raw[h])]);
  }
  for (var i = 0; i < headers.length; i++) {
    var width = headers[i].length + _kColumnPadding;
    for (final job in jobs) {
      final length = _text(job.raw[headers[i]]).length;
      if (length > width) width = length;
    }
    sheet.setColumnWidth(i, width.toDouble());
  }
  final bytes = excel.encode();
  return bytes == null ? null : ScoutWorkbook(name: fileName, bytes: bytes);
}
