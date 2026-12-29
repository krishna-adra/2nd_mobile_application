import 'dart:convert';

import 'package:excel/excel.dart';

import '../models/professional/scout_job.dart';

const String kScoutSheetName = 'Job Scout';
const String kScoutXlsxMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
const double _kDefaultColumnWidth = 22;
const double _kWideColumnWidth = 30;
const Set<String> _kWideHeaders = {
  'Job Description',
  'Match Explanation',
  'Apply Link',
};
const Set<String> _kLinkHeaders = {'Apply Link', 'official_apply_link'};
final RegExp _nonAlphanumeric = RegExp(r'[^a-zA-Z0-9]');
final RegExp _safeLink = RegExp(r'^https?://', caseSensitive: false);

/// Fields the Job Scout export never writes (web: the `...rest` destructure in
/// `downloadJobsExcel`).
const Set<String> kScoutExportOmit = {
  'feedback',
  'id',
  'is_similar',
  'result_type',
  'saved_status',
  'exact_match',
  'experience_required',
  'industry',
};

/// Friendly column names (web: `job_scout_excel_headers`).
const Map<String, String> kScoutExcelHeaders = {
  'company_name': 'Company Name',
  'company_type': 'Company Type',
  'description': 'Job Description',
  'employment_type': 'Employment Type',
  'job_title': 'Job Title',
  'location': 'Job Location',
  'match_tag': 'Match Category',
  'official_apply_link': 'Apply Link',
  'source': 'Job Source',
  'work_mode': 'Work Mode',
  'similar_reason': 'Match Explanation',
};

/// A generated workbook: file [name] and its [bytes].
class ScoutWorkbook {
  const ScoutWorkbook({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;
}

/// File name the web uses: `<job role without symbols>_<date>.xlsx`, with "/"
/// in the date written as "-".
String scoutXlsxName({required String jobRole, required String date}) {
  final base = [
    jobRole.replaceAll(_nonAlphanumeric, ''),
    date.replaceAll('/', '-'),
  ].where((e) => e.isNotEmpty).join('_');
  return '${base.isEmpty ? 'career_2C_agent_jobs' : base}.xlsx';
}

/// Column headers: the fields of the first job (backend order) minus [omit],
/// renamed through [kScoutExcelHeaders].
List<String> scoutXlsxHeaders(
  List<ScoutJob> jobs, {
  Set<String> omit = kScoutExportOmit,
}) => jobs.isEmpty
    ? const []
    : [
        for (final key in jobs.first.raw.keys)
          if (!omit.contains(key)) kScoutExcelHeaders[key] ?? key,
      ];

/// One export row keyed by friendly header. 2nd Careers jobs get their share
/// URL (built by [secondCareersUrl] from the numeric job id) as Apply Link.
Map<String, Object?> scoutExportRow(
  ScoutJob job, {
  Set<String> omit = kScoutExportOmit,
  String? Function(int id)? secondCareersUrl,
}) {
  final row = <String, Object?>{};
  for (final entry in job.raw.entries) {
    if (omit.contains(entry.key)) continue;
    var value = entry.value;
    if (entry.key == 'official_apply_link' && job.isSecondCareers) {
      final id = int.tryParse(job.applyLink.trim());
      final url = id == null ? null : secondCareersUrl?.call(id);
      if (url != null) value = url;
    }
    row[kScoutExcelHeaders[entry.key] ?? entry.key] = value;
  }
  return row;
}

CellValue _cell(Object? value, {required bool link}) {
  if (link && value is String && _safeLink.hasMatch(value.trim())) {
    final url = value.trim().replaceAll('"', '%22');
    return FormulaCellValue('HYPERLINK("$url","$url")');
  }
  return switch (value) {
    null => TextCellValue(''),
    final bool b => BoolCellValue(b),
    final int i => IntCellValue(i),
    final double d => DoubleCellValue(d),
    final String s => TextCellValue(s),
    _ => TextCellValue(jsonEncode(value)),
  };
}

Border get _thin =>
    Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.black);

/// Builds the styled Job Scout workbook (web: `downloadJobsExcel` with
/// `styleExcelSheet` and `addExcelHyperlinks`): sheet [kScoutSheetName], bold
/// header row, thin borders, wrapped top-aligned text, wider description /
/// explanation / link columns and clickable http(s) Apply Links. Returns null
/// when [jobs] is empty.
ScoutWorkbook? buildScoutWorkbook({
  required List<ScoutJob> jobs,
  required String fileName,
  Set<String> omit = kScoutExportOmit,
  String? Function(int id)? secondCareersUrl,
}) {
  if (jobs.isEmpty) return null;
  final headers = scoutXlsxHeaders(jobs, omit: omit);
  final excel = Excel.createExcel();
  final defaultName = excel.getDefaultSheet() ?? 'Sheet1';
  excel.rename(defaultName, kScoutSheetName);
  final sheet = excel[kScoutSheetName];
  final body = CellStyle(
    verticalAlign: VerticalAlign.Top,
    textWrapping: TextWrapping.WrapText,
    leftBorder: _thin,
    rightBorder: _thin,
    topBorder: _thin,
    bottomBorder: _thin,
  );
  final head = body.copyWith(boldVal: true);
  final linkStyle = body.copyWith(
    fontColorHexVal: ExcelColor.blue,
    underlineVal: Underline.Single,
  );
  sheet.appendRow([for (final h in headers) TextCellValue(h)]);
  for (var c = 0; c < headers.length; c++) {
    sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0))
            .cellStyle =
        head;
    sheet.setColumnWidth(
      c,
      _kWideHeaders.contains(headers[c])
          ? _kWideColumnWidth
          : _kDefaultColumnWidth,
    );
  }
  for (var r = 0; r < jobs.length; r++) {
    final row = scoutExportRow(
      jobs[r],
      omit: omit,
      secondCareersUrl: secondCareersUrl,
    );
    sheet.appendRow([
      for (final h in headers) _cell(row[h], link: _kLinkHeaders.contains(h)),
    ]);
    for (var c = 0; c < headers.length; c++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1),
      );
      final isLink =
          _kLinkHeaders.contains(headers[c]) && cell.value is FormulaCellValue;
      cell.cellStyle = isLink ? linkStyle : body;
    }
  }
  final bytes = excel.encode();
  return bytes == null ? null : ScoutWorkbook(name: fileName, bytes: bytes);
}
