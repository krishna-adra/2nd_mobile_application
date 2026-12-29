import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/scout_job.dart';
import 'package:second_careers/utils/scout_xlsx.dart';

ScoutJob _job(int id, String title, {String source = 'Web', String link = 'https://x.test/a'}) => ScoutJob.fromJson({
  'id': id,
  'job_title': title,
  'company_name': 'Acme',
  'official_apply_link': link,
  'source': source,
  'match_tag': 'Best match',
  'similar_reason': 'Same field',
  'saved_status': 'saved',
  'result_type': 'best',
  'feedback': {'thumb_type': 'up', 'reasons': <String>[]},
});

void main() {
  test('file name follows the web: role without symbols, date with dashes', () {
    expect(scoutXlsxName(jobRole: 'Data Lead', date: '12/10/2026'), 'DataLead_12-10-2026.xlsx');
    expect(scoutXlsxName(jobRole: 'A/B: Test', date: 'today'), 'ABTest_today.xlsx');
    expect(scoutXlsxName(jobRole: '', date: ''), 'career_2C_agent_jobs.xlsx');
  });

  test('headers are friendly names and internal fields are dropped', () {
    final headers = scoutXlsxHeaders([_job(1, 'Engineer')]);
    expect(headers, containsAll(['Job Title', 'Company Name', 'Apply Link', 'Job Source', 'Match Category', 'Match Explanation']));
    for (final dropped in ['id', 'feedback', 'saved_status', 'result_type', 'job_title']) {
      expect(headers, isNot(contains(dropped)));
    }
  });

  test('2nd Careers jobs export their share URL as the apply link', () {
    final job = _job(7, 'Lead', source: '2nd Careers Job', link: '42');
    final row = scoutExportRow(job, secondCareersUrl: (id) => 'https://app.test/job/$id');
    expect(row['Apply Link'], 'https://app.test/job/42');
    final partner = scoutExportRow(_job(8, 'Other'), secondCareersUrl: (id) => 'nope');
    expect(partner['Apply Link'], 'https://x.test/a');
  });

  test('workbook is the styled Job Scout sheet with a row per job and a clickable link', () {
    final jobs = [_job(1, 'Engineer'), _job(2, 'Designer')];
    final book = buildScoutWorkbook(jobs: jobs, fileName: 'x.xlsx')!;
    final excel = Excel.decodeBytes(book.bytes);
    expect(excel.tables.keys, [kScoutSheetName]);
    final rows = excel[kScoutSheetName].rows;
    expect(rows.length, 3);
    final headers = rows[0].map((c) => c?.value.toString()).toList();
    final titleCol = headers.indexOf('Job Title');
    expect(rows[1][titleCol]?.value.toString(), 'Engineer');
    expect(rows[2][titleCol]?.value.toString(), 'Designer');
    expect(rows[0][titleCol]?.cellStyle?.isBold, isTrue);
    final linkCol = headers.indexOf('Apply Link');
    expect(rows[1][linkCol]?.value, isA<FormulaCellValue>());
    expect(book.name, 'x.xlsx');
  });

  test('empty results produce no workbook', () {
    expect(buildScoutWorkbook(jobs: const [], fileName: 'x.xlsx'), isNull);
  });
}
