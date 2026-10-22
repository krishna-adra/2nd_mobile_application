import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../json/employer/post_job_json.dart';
import '../../models/employer/about_company_access.dart';
import '../../models/employer/job_form.dart';
import '../../models/employer/job_form_reader.dart';
import '../../models/employer/job_modes.dart';
import '../../models/employer/job_payload.dart';
import '../../models/employer/post_job_access.dart';
import '../../models/employer/post_job_listing.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/post_job_service.dart';
import '../../validate/common/validators.dart';
import '../../validate/employer/create_job_validator.dart';

/// Progress of the auto-saved draft shown above the footer buttons.
enum SaveState { idle, saving, saved }

/// The post-a-job wizard (web: `employer/home/multistepform`). It holds the
/// form, the current page and the validation errors; the first three form
/// pages auto-save a draft like the web, and the review page publishes.
class PostJobStore extends ChangeNotifier {
  PostJobStore(
    this._service, {
    Future<PostJobJson> Function()? loadJson,
    this.allowedUsers,
  }) : _loadJson = loadJson ?? PostJobJson.load;

  final PostJobService _service;
  final Future<PostJobJson> Function() _loadJson;

  /// Allow-list of user ids for the about-company box (see [canEditAboutCompany]).
  final String? allowedUsers;

  PostJobJson? _json;
  PostJobAccess _access = const PostJobAccess();
  JobForm _form = JobForm.blank();
  PostMode _mode = PostMode.newJob;
  PostStage _stage = PostStage.how;
  FormErrors _errors = const {};
  bool _isEdit = false;
  bool _returnToReview = false;
  bool _isLoading = true;
  String? _loadError;
  SaveState _saveState = SaveState.idle;
  DateTime? _savedAt;
  bool _isPublishing = false;
  PublishResult? _result;
  String? _message;
  String _baseline = '';

  PostJobJson? get json => _json;
  PostJobAccess get access => _access;
  JobForm get form => _form;
  PostMode get mode => _mode;
  PostStage get stage => _stage;
  FormErrors get errors => _errors;
  bool get isEdit => _isEdit;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  SaveState get saveState => _saveState;
  DateTime? get savedAt => _savedAt;
  bool get isPublishing => _isPublishing;
  PublishResult? get result => _result;
  int get errorCount => errorFieldCount(_errors);
  bool get showAboutCompany =>
      canEditAboutCompany(_access.userId, raw: allowedUsers);

  /// Whether an edit changed anything since the job was loaded (drives the
  /// "discard changes?" prompt on close).
  bool get hasUnsavedChanges =>
      _isEdit && _result == null && _snapshot() != _baseline;

  String _snapshot() => jsonEncode(buildJobPayload(_form, mode: _mode));

  /// Whether finishing a step saves a draft: new posts and resumed drafts, not edits.
  bool get autoSaves =>
      !_isEdit && (_mode == PostMode.newJob || _mode == PostMode.draft);

  /// A message for the screen to toast, once.
  String? takeMessage() {
    final message = _message;
    _message = null;
    return message;
  }

  /// Opens the wizard fresh: blank form on the start page, or the job
  /// [editJobId] on its first form page (web edit flow: Previous / Next
  /// through the steps, then Review with "Update").
  Future<void> start({String? editJobId}) async {
    _form = JobForm.blank();
    _mode = PostMode.newJob;
    _stage = PostStage.how;
    _errors = const {};
    _isEdit = editJobId != null;
    _returnToReview = false;
    _saveState = SaveState.idle;
    _result = null;
    _loadError = null;
    _isLoading = true;
    notifyListeners();
    try {
      // The asset, the access check and the job being edited do not depend on
      // each other: fetch them together.
      final (json, access, job) = await (
        _json != null ? Future.value(_json!) : _loadJson(),
        _service.fetchAccess(),
        editJobId == null ? Future.value() : _service.fetchJob(editJobId),
      ).wait;
      _json = json;
      _access = access;
      if (job != null) {
        _form = jobFormFromBackend(job.raw, _json!);
        _stage = PostStage.basics;
        _baseline = _snapshot();
      }
    } on ApiException catch (e) {
      _loadError = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setMode(PostMode mode) {
    _mode = mode;
    notifyListeners();
  }

  /// Changes the form and refreshes the errors of the current page, so a
  /// message disappears as soon as its field is fixed.
  void edit(void Function(JobForm form) change) {
    change(_form);
    if (_errors.isNotEmpty) {
      final now = validateCreateJob(_form, _stage);
      _errors = {
        for (final key in _errors.keys)
          if (now.containsKey(key)) key: now[key]!,
      };
    }
    notifyListeners();
  }

  /// Starts a new post from the blank form.
  void startBlank() {
    _form = JobForm.blank();
    _mode = PostMode.newJob;
    _goTo(PostStage.basics);
  }

  /// Fills the form from a past job (review page, as in the web) or resumes
  /// a draft at the step after the last saved one.
  void useListing(PostJobListing listing, PostMode mode) {
    final json = _json;
    if (json == null) return;
    _form = jobFormFromBackend(listing.raw, json);
    _mode = mode;
    final resume = mode == PostMode.draft
        ? PostStage.values[listing.resumeStep - 1]
        : PostStage.review;
    _goTo(resume);
  }

  void _goTo(PostStage stage) {
    _stage = stage;
    _errors = const {};
    notifyListeners();
  }

  /// Jumps to a form page from the review page's Edit buttons; Next then
  /// returns straight to the review (when editing a posted job Next walks the
  /// steps in order, like the web).
  void editSection(PostStage stage) {
    _returnToReview = !_isEdit;
    _goTo(stage);
  }

  /// Steps back; false means the first page is showing and the screen should close.
  bool back() {
    if (_isPublishing) return true;
    if (_returnToReview) {
      _returnToReview = false;
      _goTo(PostStage.review);
      return true;
    }
    if (_stage == PostStage.how || (_isEdit && _stage == PostStage.basics)) {
      return false;
    }
    _goTo(PostStage.values[_stage.index - 1]);
    return true;
  }

  /// Validates the current page, saves the draft and moves on. False when
  /// validation or saving failed (errors are set / a message is queued).
  Future<bool> next() async {
    final errors = validateCreateJob(_form, _stage);
    if (errors.isNotEmpty) {
      _errors = errors;
      notifyListeners();
      return false;
    }
    if (autoSaves &&
        _stage != PostStage.review &&
        _stage != PostStage.how &&
        !await _saveDraft()) {
      return false;
    }
    final target = _returnToReview
        ? PostStage.review
        : PostStage.values[_stage.index + 1];
    _returnToReview = false;
    _goTo(target);
    return true;
  }

  Future<bool> _saveDraft() async {
    _saveState = SaveState.saving;
    notifyListeners();
    try {
      final keyId = await _service.saveDraft(
        buildDraftPayload(_form, stage: _stage, mode: _mode),
      );
      if (keyId.isNotEmpty) _form.id = keyId;
      _saveState = SaveState.saved;
      _savedAt = DateTime.now();
      return true;
    } on ApiException catch (e) {
      _saveState = SaveState.idle;
      _message = e.message;
      return false;
    } finally {
      notifyListeners();
    }
  }

  /// Validates every page and posts (or updates) the job. When something is
  /// missing the first page that needs fixing opens, with its errors.
  Future<bool> publish() async {
    final errors = validateCreateJob(_form, PostStage.review);
    if (errors.isNotEmpty) {
      final first = PostStage.values.firstWhere(
        (s) => errors.keys.any((k) => stageOfError(k) == s),
      );
      _stage = first;
      _errors = validateCreateJob(_form, first);
      _returnToReview = !_isEdit;
      notifyListeners();
      return false;
    }
    _isPublishing = true;
    notifyListeners();
    try {
      _result = await _service.publish(
        buildJobPayload(_form, mode: _mode),
        isEdit: _isEdit,
      );
      return true;
    } on ApiException catch (e) {
      _message = e.message;
      return false;
    } finally {
      _isPublishing = false;
      notifyListeners();
    }
  }
}
