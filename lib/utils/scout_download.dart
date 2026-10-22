import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../models/professional/scout_job.dart';
import '../models/professional/scout_past_search.dart';
import '../services/common/download_service.dart';
import 'download_feedback.dart';
import 'scout_xlsx.dart';
import 'toast.dart';

const String _kNoJobs = 'There are no jobs to download.';

/// Fields the live Job Scout export leaves out (web: `{ feedback, id, ...rest }`).
const Set<String> kScoutLiveOmit = {'id', 'feedback'};
const String kScoutLiveFileName = 'career_2C_agent_jobs.xlsx';
const String _kFailed = 'Could not create the Excel file. Please try again.';

/// Exports [jobs] to an .xlsx file saved in the phone's Downloads folder (a
/// notification and a snackbar with Open / Share follow). Returns true when
/// the file was saved.
Future<bool> downloadScoutJobs(
  BuildContext context, {
  required List<ScoutJob> jobs,
  required String fileName,
  Set<String> omit = const {},
  DownloadService? service,
}) async {
  if (jobs.isEmpty) {
    showToast(context, _kNoJobs);
    return false;
  }
  try {
    final book = buildScoutWorkbook(jobs: jobs, fileName: fileName, omit: omit);
    if (book == null) throw StateError('empty workbook');
    final bytes = Uint8List.fromList(book.bytes);
    final result = await (service ?? DownloadService.instance).download(
      context,
      bytes: bytes,
      name: book.name,
      mime: kScoutXlsxMime,
    );
    if (result == null) return false;
    if (context.mounted) {
      showDownloadSnackbar(context, result: result, service: service);
    }
    return true;
  } on Exception {
    if (context.mounted) showToast(context, _kFailed);
    return false;
  }
}

/// File name for [search]'s export.
String scoutSearchFileName(ScoutPastSearch search) =>
    scoutXlsxName(jobRole: search.jobRole, date: search.date);
