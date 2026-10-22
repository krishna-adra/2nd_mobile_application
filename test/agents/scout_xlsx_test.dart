import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/scout_job.dart';
import 'package:second_careers/utils/scout_xlsx.dart';

ScoutJob _job(int id, String title) => ScoutJob.fromJson({
  'id': id,
  'job_title': title,
  'company_name': 'Acme',
  'official_apply_link': 'https://x.test/a',
  'source': 'Web',
  'feedback': {'thumb_type': 'up', 'reasons': <String>[]},
});

void main() {
  test('file name follows the web: role_date.xlsx, unsafe characters replaced', () {
    expect(scoutXlsxName(jobRole: 'Data Lead', date: '12 Oct 2026'), 'Data Lead_12 Oct 2026.xlsx');
    expect(scoutXlsxName(jobRole: 'A/B: Test', date: 'today'), 'A-B- Test_today.xlsx');
  });

  test('workbook has the web sheet, a header row from the first job and a row per job', () {
    final jobs = [_job(1, 'Engineer'), _job(2, 'Designer')];
    final book = buildScoutWorkbook(jobs: jobs, fileName: 'x.xlsx')!;
    final excel = Excel.decodeBytes(book.bytes);
    expect(excel.tables.keys, [kScoutSheetName]);
    final rows = excel[kScoutSheetName].rows;
    expect(rows.length, 3);
    final keys = jobs.first.raw.keys.toList();
    expect(rows[0].map((c) => c?.value.toString()).toList(), keys);
    final titleCol = keys.indexOf('job_title');
    expect(rows[1][titleCol]?.value.toString(), 'Engineer');
    expect(rows[2][titleCol]?.value.toString(), 'Designer');
    expect(book.name, 'x.xlsx');
  });

  test('omit drops id and feedback like the live Job Scout export', () {
    final headers = scoutXlsxHeaders([_job(1, 'Engineer')], omit: {'id', 'feedback'});
    expect(headers, isNot(contains('id')));
    expect(headers, isNot(contains('feedback')));
    expect(headers, contains('job_title'));
  });

  test('empty results produce no workbook', () {
    expect(buildScoutWorkbook(jobs: const [], fileName: 'x.xlsx'), isNull);
  });
}
