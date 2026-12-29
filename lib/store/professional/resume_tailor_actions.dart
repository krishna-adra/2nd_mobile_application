import 'dart:async';

import '../../models/professional/resume_builder/tailor_models.dart';
import '../../services/api/api_exception.dart';
import 'resume_builder_store.dart';

const String _kOriginalLoader =
    'Reading your original resume. This can take a few seconds, please hold on.';
const String _kJobsLoader =
    'Finding the jobs on 2ndCareers that best match your profile. This can take a few seconds, please hold on.';
const String _kConfirmLoader =
    'Updating your profile and refreshing this section...';

/// The user's bubble for a step answer (web `STEP_MESSAGES`).
String stepDisplayMessage(
  TailorAction action, {
  List<String>? selected,
  String feedback = '',
}) {
  final has = selected != null && selected.isNotEmpty;
  return switch (action) {
    TailorAction.accept =>
      has ? 'Use these skills: ${selected.join(', ')}' : 'Use this',
    TailorAction.keep => 'Keep original',
    TailorAction.again => 'Write it again',
    TailorAction.pick => has ? 'Selected: ${selected.join(', ')}' : 'Confirm',
    TailorAction.pickSkip => 'Skip',
    TailorAction.change =>
      feedback.isEmpty ? 'Change something' : 'Change: $feedback',
  };
}

/// The user's bubble for an Add Missing Requirements step.
String missingDisplayMessage(Map<String, dynamic> params, String label) =>
    switch (params['step']) {
      'start' => 'Add Missing Requirements',
      'cancel' => 'Cancel',
      'confirm' => 'Confirm & Update',
      'details' => (params['text'] ?? '').toString(),
      'section' => label.isEmpty ? 'Section' : label,
      _ => 'Continue',
    };

/// The user's bubble for a job target choice (web `target_display_message`).
String targetDisplayMessage(Map<String, dynamic> body, String label) {
  if (body['kind'] == 'mismatch_no') return 'No, use another job';
  if (body['domain_ok'] == true) return 'Yes, continue';
  if (body['kind'] == 'title' || body['kind'] == 'domain') {
    return body['requirements'] != null
        ? 'Confirmed the requirements'
        : (body['text'] ?? '').toString();
  }
  return body['kind'] == 'job'
      ? (label.isEmpty ? 'Customise for this job' : label)
      : 'Pasted a job description';
}

/// Customise the resume for a job: every action is a request that adds
/// Navi's next message and card to the chat (web `useTailorActions`).
class ResumeTailorActions {
  ResumeTailorActions(this._store);

  final ResumeBuilderStore _store;

  bool get busy => _store.state.chatbotLoading;

  Future<void> _run(
    Future<TailorReply> Function() call, {
    String display = '',
    String? loader,
    TailorReply Function(TailorReply)? mapReply,
    void Function(TailorReply)? onSuccess,
  }) async {
    _store.update(
      (s) => s.tailorRequested(displayMessage: display, loaderText: loader),
    );
    TailorReply? reply;
    try {
      reply = await call();
      onSuccess?.call(reply);
    } on ApiException catch (e) {
      _store.toast(e.message);
    } finally {
      final r = reply == null ? null : (mapReply?.call(reply) ?? reply);
      _store.update((s) => s.tailorFinished(r));
    }
  }

  /// [label] is the words the user tapped ("Customise my resume for a job").
  Future<void> choices({String display = 'Customise my resume for a job'}) =>
      _run(_store.tailorService.choices, display: display);

  Future<void> replace(TailoredVersion version) async {
    final known = _store.applyJob.isNotEmpty;
    await _run(
      () => _store.tailorService.choices({
        'replace_id': version.id,
        if (known) 'job_known': true,
      }),
      display: 'Replace ${version.title}',
    );
    // From Apply Now the job is already known: carry on with it.
    if (known) {
      await _run(
        () => _store.tailorService.target({
          'kind': 'job',
          'job_id': _store.applyJob,
          'confirm': true,
          'quiet': true,
        }),
      );
    }
  }

  Future<void> cancelReplace() => _run(
    () => _store.tailorService.choices({'cancel': true}),
    display: 'Cancel',
  );

  Future<void> differentRole() => _run(
    () => _store.tailorService.choices({'different': true}),
    display: 'Customise for a Different Role',
  );

  Future<void> source(String key, String title) => _run(
    () => _store.tailorService.source(key),
    display: 'Use my ${title.toLowerCase()}',
    loader: key == 'original' ? _kOriginalLoader : null,
  );

  Future<void> jobs() => _run(
    _store.tailorService.jobs,
    display: 'Pick from jobs on 2ndCareers',
    loader: _kJobsLoader,
  );

  Future<void> noneOfThese() => _run(
    () => _store.tailorService.jobs({'none': true}),
    display: 'None of these',
    loader: _kJobsLoader,
  );

  Future<void> searchJobs(String query) => _run(
    () => _store.tailorService.jobs({'query': query}),
    display: query,
    loader: _kJobsLoader,
  );

  Future<void> addExperience(String domain) =>
      _store.send('Yes, I want to add experience that fits $domain');

  /// [body] is `{kind, text | job_id, ...}`; [label] the job title tapped.
  Future<void> target(Map<String, dynamic> body, {String label = ''}) => _run(
    () => _store.tailorService.target(body),
    display: targetDisplayMessage(body, label),
  );

  Future<void> missing(Map<String, dynamic> params, {String label = ''}) {
    final edited = params['step'] == 'confirm' && params['additions'] is List
        ? (params['additions'] as List).map((e) => e.toString()).toList()
        : null;
    return _run(
      () => _store.tailorService.missing(params),
      display: missingDisplayMessage(params, label),
      loader: params['step'] == 'confirm' ? _kConfirmLoader : null,
      onSuccess: edited == null
          ? null
          : (_) =>
                _showEditedAdditions(params['version_id'].toString(), edited),
    );
  }

  /// After a confirmed edit the confirmation card shows the edited text.
  void _showEditedAdditions(String versionId, List<String> additions) {
    _store.update((s) {
      final messages = [...s.messages];
      for (var i = messages.length - 1; i >= 0; i--) {
        final card = messages[i].card;
        if (card?['type'] == 'tailor_missing_review' &&
            card?['version_id'].toString() == versionId) {
          messages[i] = messages[i].copyWith(
            card: {...card!, 'additions': additions, 'edited': true},
          );
          break;
        }
      }
      return s.copyWith(messages: messages);
    });
  }

  Future<void> step({
    required String versionId,
    required TailorAction action,
    String feedback = '',
    List<String>? selected,
  }) => _run(
    () => _store.tailorService.step(
      versionId: versionId,
      action: action,
      feedback: feedback,
      selected: selected,
    ),
    display: stepDisplayMessage(action, selected: selected, feedback: feedback),
  );

  Future<void> continueVersion(String versionId) => _run(
    () => _store.tailorService.continueVersion(versionId),
    display: 'Continue where I left off',
    mapReply: (r) => r.isDone
        ? const TailorReply(
            message: 'Okay, let\'s carry on from where we left off.',
            card: null,
            view: null,
            isDone: true,
          )
        : r,
  );
}
