import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/professional/resume_builder/conversation_models.dart';
import '../../models/professional/resume_builder/generated_resume.dart';
import '../../models/professional/resume_builder/tailor_models.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/resume_builder_service.dart';
import '../../services/professional/resume_tailor_service.dart';

/// The three tabs of the profile resume card (web `ResumeTabs`).
enum ResumeTab {
  original('Your Resume'),
  generated('2C Resume'),
  tailored('Customised Resume');

  const ResumeTab(this.label);
  final String label;
}

/// How long to wait before asking again while the ATS checks are still running.
const Duration kAtsRefreshDelay = Duration(seconds: 8);
const String kResumeLoadFailed = 'Something went wrong. Please try again.';

/// State of the profile's resume tabs and its Private Profile Details card:
/// the 2C (Navi generated) resume, the customised resumes and the notice
/// period / pay range. Each part is null while it loads, and a failed load
/// shows the empty state (web `NaviResumeCard`, `TailoredResumesCard`,
/// `PrivateProfileDetailsCard`).
class ProfileResumeStore extends ChangeNotifier {
  ProfileResumeStore(
    this._builder,
    this._tailor, {
    this.atsRefreshDelay = kAtsRefreshDelay,
  });

  final ResumeBuilderService _builder;
  final ResumeTailorService _tailor;
  final Duration atsRefreshDelay;

  ResumeTab _tab = ResumeTab.original;
  GeneratedResume? _generated;
  List<TailoredVersion>? _versions;
  PrivateDetails? _details;
  bool _detailsLoading = true;
  String _downloadFormat = '';
  Timer? _atsTimer;
  int _generatedRequest = 0;
  bool _disposed = false;

  /// Used by the customised resume download sheet.
  ResumeTailorService get tailorService => _tailor;

  ResumeTab get tab => _tab;

  /// Null until the first load finished: nothing is shown meanwhile.
  GeneratedResume? get generated => _generated;
  List<TailoredVersion>? get versions => _versions;

  /// Null when the details never loaded ("Not added yet").
  PrivateDetails? get details => _details;
  bool get isDetailsLoading => _detailsLoading;

  /// The format whose file is being made or saved; only its button spins.
  String get downloadFormat => _downloadFormat;
  bool get isDownloading => _downloadFormat.isNotEmpty;

  void selectTab(ResumeTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
    // The tab loads again each time it is opened, like the web.
    switch (tab) {
      case ResumeTab.generated:
        unawaited(loadGenerated());
      case ResumeTab.tailored:
        _versions = null;
        unawaited(loadTailored());
      case ResumeTab.original:
        _atsTimer?.cancel();
    }
  }

  /// Forgets everything on sign-out. Does not notify.
  void reset() {
    _atsTimer?.cancel();
    _tab = ResumeTab.original;
    _generated = null;
    _versions = null;
    _details = null;
    _detailsLoading = true;
    _downloadFormat = '';
    _generatedRequest++;
  }

  /// Loads the 2C resume. [quiet] (the ATS re-check) keeps the file on screen
  /// instead of blanking it.
  Future<void> loadGenerated({bool quiet = false}) async {
    final token = ++_generatedRequest;
    _atsTimer?.cancel();
    if (!quiet) {
      _generated = null;
      notifyListeners();
    }
    final result = await _builder.generatedResume();
    if (token != _generatedRequest || _disposed) return;
    _generated = result;
    notifyListeners();
    if (result.atsPending && _tab == ResumeTab.generated) {
      _atsTimer = Timer(atsRefreshDelay, () => loadGenerated(quiet: true));
    }
  }

  /// Loads the customised resumes; resolves to the error message (for a toast)
  /// when it failed. The list is empty then.
  Future<String?> loadTailored() async {
    String? error;
    List<TailoredVersion> versions = const [];
    try {
      versions = await _tailor.list();
    } on ApiException catch (e) {
      error = e.message.isEmpty ? kResumeLoadFailed : e.message;
    } on Object {
      error = kResumeLoadFailed;
    }
    if (_disposed) return error;
    _versions = versions;
    notifyListeners();
    return error;
  }

  Future<void> loadDetails() async {
    _detailsLoading = true;
    notifyListeners();
    PrivateDetails? loaded;
    try {
      loaded = await _builder.privateDetails();
    } on Object {
      loaded = null;
    }
    if (_disposed) return;
    _details = loaded;
    _detailsLoading = false;
    notifyListeners();
  }

  /// Saves the notice period and pay range; resolves to an error message or
  /// null. The card reloads afterwards.
  Future<String?> saveDetails(PrivateDetails details) async {
    try {
      await _builder.savePrivateDetails(details);
    } on ApiException catch (e) {
      return e.message.isEmpty ? kResumeLoadFailed : e.message;
    } on Object {
      return kResumeLoadFailed;
    }
    unawaited(loadDetails());
    return null;
  }

  /// Makes the 2C resume in [format] and hands its CDN path to [save] (which
  /// fetches and stores the file); the button spins until [save] ends.
  /// Resolves to an error message, or null.
  Future<String?> downloadGenerated(
    String format, {
    required Future<void> Function(String path) save,
  }) async {
    if (isDownloading) return null;
    unawaited(
      _builder.track('download', {'format': format, 'place': 'profile_page'}),
    );
    _downloadFormat = format;
    notifyListeners();
    String? error;
    try {
      final path = await _builder.downloadGenerated(format);
      if (path.isNotEmpty) await save(path);
    } on ApiException catch (e) {
      error = e.message.isEmpty ? kResumeLoadFailed : e.message;
    } on Object {
      error = kResumeLoadFailed;
    }
    _downloadFormat = '';
    if (!_disposed) notifyListeners();
    return error;
  }

  @override
  void dispose() {
    _disposed = true;
    _atsTimer?.cancel();
    super.dispose();
  }
}
