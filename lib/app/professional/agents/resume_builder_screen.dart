import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/employer/applicants/document_viewer_screen.dart';
import '../../../components/professional/agents/resume/profile_edit_sheet.dart';
import '../../../components/professional/agents/resume/resume_button.dart';
import '../../../components/professional/agents/resume/resume_chat_view.dart';
import '../../../components/professional/agents/resume/resume_complete_sheets.dart';
import '../../../components/professional/agents/resume/resume_info_cards.dart';
import '../../../components/professional/agents/resume/resume_panel_view.dart';
import '../../../components/professional/agents/resume/tailor_card_context.dart';
import '../../../components/professional/agents/resume/tailor_download_sheet.dart';
import '../../../config/cdn_url.dart';
import '../../../json/professional/resume_builder_json.dart';
import '../../../models/professional/resume_builder/resume_builder_args.dart';
import '../../../models/professional/resume_builder/resume_agent_reply.dart';
import '../../../models/professional/resume_builder/resume_chat_state.dart';
import '../../../models/professional/resume_builder/tailor_models.dart';
import '../../../services/api/api_exception.dart';
import '../../../services/common/document_loader.dart';
import '../../../services/common/download_service.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/professional/resume_builder_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/download_feedback.dart';
import '../../../utils/download_trigger.dart';
import '../../../utils/pick_file.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/file_rules.dart';
import '../../common/offline/offline_view.dart';
import 'agents_routes.dart';
import 'resume_templates_screen.dart';

enum _Tab { chat, profile, tailored }

/// 2C Resume Builder: chat with Navi, the live Career Profile, and the
/// customised resume of a job, in three tabs (web: the
/// `2c_agent/resume_builder` page, which shows chat and profile side by side).
class ResumeBuilderScreen extends StatefulWidget {
  const ResumeBuilderScreen({super.key, this.args = const ResumeBuilderArgs()});

  final ResumeBuilderArgs args;

  @override
  State<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends State<ResumeBuilderScreen> {
  late final Future<ResumeBuilderJson> _data = ResumeBuilderJson.load();
  late final ResumeBuilderStore _store = context.read<ResumeBuilderStore>();
  final TextEditingController _message = TextEditingController();
  final TextEditingController _paste = TextEditingController();
  _Tab _tab = _Tab.chat;
  bool _pasteOpen = false;
  bool _sawTailorView = false;

  static const FileRule _uploadRule = FileRule(
    extensions: ['pdf', 'docx'],
    invalidTypeMessage: 'Please upload a .pdf or .docx file',
  );

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStore);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _store.open(
          applyJob: widget.args.applyJobId,
          returnTo: widget.args.returnTo,
        );
      }
    });
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    _message.dispose();
    _paste.dispose();
    _store.trackEvent('exited', {'started': !_store.state.needsStart});
    super.dispose();
  }

  void _onStore() {
    if (!mounted) return;
    final toast = _store.takeToast();
    if (toast != null && toast.isNotEmpty) showToast(context, toast);
    // The customised resume appeared: a tab for it shows up (no forced jump).
    final has = _store.state.tailorView != null;
    if (has != _sawTailorView) setState(() => _sawTailorView = has);
  }

  // ---- Chat ----------------------------------------------------------------

  void _send(String text) {
    final msg = text.trim();
    if (msg.isEmpty || _store.state.chatbotLoading) return;
    if (_handleMissingTyped(msg)) return;
    _store.send(msg);
  }

  /// While Add Missing Requirements waits, what the user types belongs to that
  /// step (web `createMissingTypedHandler`, simplified).
  bool _handleMissingTyped(String msg) {
    final card = _store.state.latestTailorCard;
    if (card == null || !kTailorMissingCardTypes.contains(card['type']))
      return false;
    _message.clear();
    final lower = msg.toLowerCase();
    final version = card['version_id'];
    switch (card['type']) {
      case 'tailor_missing_input':
        if (msg.length < 3) {
          _store.sayLocal(msg, 'Please tell me a little more.');
        } else {
          _store.tailor.missing({
            'version_id': version,
            'step': 'details',
            'section': card['section'],
            'text': msg,
          });
        }
      case 'tailor_missing_review':
        if (RegExp(r'^(yes|y|ok|okay|confirm|sure|go ahead|add)\b')
            .hasMatch(lower)) {
          _store.tailor.missing({
            'version_id': version,
            'step': 'confirm',
            'section': card['section'],
          });
        } else if (RegExp(r"^(no|n|cancel|stop|don'?t)\b").hasMatch(lower)) {
          _store.tailor.missing({'version_id': version, 'step': 'cancel'});
        } else {
          _store.sayLocal(msg, 'Please tap Confirm & Update or Cancel above.');
        }
      default:
        _store.sayLocal(
          msg,
          'Please tap one of the options above so I add your details to the right place.',
        );
    }
    return true;
  }

  void _submitBox() {
    final text = _message.text;
    if (text.trim().isEmpty || _store.state.chatbotLoading) return;
    _message.clear();
    _send(text);
  }

  Future<void> _upload() async {
    final file = await pickValidatedFile(context, _uploadRule);
    if (file != null) unawaited(_store.startUpload(file));
  }

  void _startOption(ResumeStartOption option) {
    switch (option.mode) {
      case 'upload':
        _upload();
      case 'profile_page':
        _goProfile();
      case 'existing_profile':
        _store.startExistingProfile(option.label);
      case 'paste':
        setState(() => _pasteOpen = true);
    }
  }

  void _goProfile() {
    context.read<NavStore>().select(MainTab.profile);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  void _sendPaste() {
    final text = _paste.text.trim();
    if (text.isEmpty) {
      showToast(context, 'Resume text is required');
      return;
    }
    setState(() => _pasteOpen = false);
    _paste.clear();
    _store.startPaste(text);
  }

  // ---- History / clear -------------------------------------------------------

  Future<void> _openHistory() async {
    _store.trackEvent('previous_chats');
    await Navigator.of(context).pushNamed(AgentsRoutes.resumeHistory);
    if (mounted) setState(() => _pasteOpen = false);
  }

  Future<void> _clear() async {
    setState(() {
      _pasteOpen = false;
      _tab = _Tab.chat;
    });
    await _store.clear();
  }

  // ---- Finish ----------------------------------------------------------------

  Future<void> _finish(ResumeBuilderJson data) async {
    _store.trackFinish();
    final template = await Navigator.of(context).pushNamed<String>(
      AgentsRoutes.resumeTemplates,
      arguments: ResumeTemplatesArgs(
        mode: ResumeTemplateMode.finish,
        templates: _store.state.templates,
        value: _store.state.template,
      ),
    );
    if (template == null || !mounted) return;
    var status = await _store.complete(const {});
    if (!mounted) return;
    if (status == 'needs_confirmation') {
      final done = await ResumeCompleteConfirmSheet.show(
        context,
        data: data,
        defaultFileName: _store.defaultFileName,
        hasGenerated: _store.state.generatedResume.isNotEmpty,
        onCreate: (params) async => status = await _store.complete(params),
      );
      if (done != true || !mounted) return;
      status = 'done';
    }
    if (status != 'done' || !mounted) return;
    final choice = await ResumeCompleteSuccessSheet.show(
      context,
      isSeparate: _store.state.separateResume,
    );
    if (choice == 'profile' && mounted) _goProfile();
  }

  // ---- Customised resume -------------------------------------------------------

  Future<void> _chooseTemplate(
    Map<String, dynamic> card,
    ResumeBuilderJson data,
  ) async {
    final versionId = '${card['version_id']}';
    final view = _store.state.tailorView;
    final title = '${card['target_title'] ?? view?.targetTitle ?? ''}';
    final template = await Navigator.of(context).pushNamed<String>(
      AgentsRoutes.resumeTemplates,
      arguments: ResumeTemplatesArgs(
        mode: ResumeTemplateMode.tailor,
        templates: _store.state.templates,
        value: view?.template.isNotEmpty == true
            ? view!.template
            : _store.state.template,
        versionId: versionId,
      ),
    );
    if (template == null || !mounted) return;
    _store.trackEvent('template_selected_tailor', {
      'template': template,
      'version_id': versionId,
    });
    final result = await TailorDownloadSheet.show(
      context,
      data: data,
      service: _store.tailorService,
      versionId: versionId,
      template: template,
      defaultFileName: _store.defaultFileName,
      targetTitle: title,
    );
    if (result == null || !mounted) return;
    final newView = result.view;
    if (newView != null) _store.update((s) => s.copyWith(tailorView: newView));
    final path = result.requestedPath;
    final url = path == null ? null : resolveCdnUrl(path);
    if (url != null) await runUrlDownload(context, url);
  }

  Future<void> _previewSource(String source, String name) async {
    try {
      final file = await _store.tailorService.file(source: source);
      if (!mounted) return;
      final fileName = file.name.isEmpty ? name : file.name;
      if (RegExp(r'\.pdf$', caseSensitive: false).hasMatch(fileName)) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DocumentViewerScreen(
              title: fileName,
              url: 'resume.pdf',
              loader: _MemoryLoader(file.bytes),
            ),
          ),
        );
      } else {
        final result = await DownloadService.instance.download(
          context,
          bytes: file.bytes,
          name: fileName.isEmpty ? 'resume' : fileName,
          mime: 'application/octet-stream',
        );
        if (result != null && mounted)
          showDownloadSnackbar(context, result: result);
      }
    } on ApiException {
      if (mounted)
        showToast(
          context,
          "I couldn't open that resume just now. Please try again.",
        );
    } on Exception {
      if (mounted)
        showToast(
          context,
          "I couldn't open that resume just now. Please try again.",
        );
    }
  }

  void _openPreview(String path, [String title = 'Resume preview']) =>
      DocumentViewerScreen.open(
        context,
        title: title,
        url: resolveCdnUrl(path),
      );

  TailorCardContext _ctxFor(
    ResumeBuilderJson data,
    Map<String, dynamic>? card,
    bool isLatest,
  ) {
    final canBack =
        _store.applyJob.isNotEmpty ||
        _store.returnTo.isNotEmpty ||
        card?['job_id'] != null;
    return TailorCardContext(
      tailor: _store.tailor,
      data: data,
      isLatest: isLatest,
      onChooseTemplate: (c) => _chooseTemplate(c, data),
      onPreviewSource: _previewSource,
      onOpenPreview: _openPreview,
      onBackToJob: canBack
          ? (c) => Navigator.of(context).pop(
              ResumeBuilderResult(
                versionId: '${c['version_id'] ?? ''}',
                jobId: '${c['job_id'] ?? _store.applyJob}',
              ),
            )
          : null,
      onReturnJobs: () {
        context.read<NavStore>().select(MainTab.jobs);
        Navigator.of(context).popUntil((r) => r.isFirst);
      },
    );
  }

  Future<void> _edit(
    ResumeBuilderJson data,
    String section,
    Map<String, dynamic>? entry,
  ) {
    final profile = _store.state.profile;
    if (profile == null) return Future.value();
    return ProfileEditSheet.show(
      context,
      section: section,
      entry: entry,
      profile: profile,
      data: data,
      onSave: _store.saveProfile,
    );
  }

  // ---- Build -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ResumeBuilderStore>();
    final state = store.state;
    return Scaffold(
      backgroundColor: AppColors.bg,
      resizeToAvoidBottomInset: true,
      body: FutureBuilder<ResumeBuilderJson>(
        future: _data,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null)
            return const Center(child: CircularProgressIndicator());
          return Column(
            children: [
              _header(data, state),
              if (state.needsStart == false &&
                  !state.isCustomising &&
                  state.progress != null)
                _progress(state),
              _tabs(state),
              Expanded(child: _content(store, data)),
              if (_tab == _Tab.chat) _footer(state),
              if (_tab == _Tab.profile &&
                  state.hasStarted &&
                  !state.compareOpen)
                _finishBar(store, data),
            ],
          );
        },
      ),
    );
  }

  Widget _header(ResumeBuilderJson data, ResumeChatState state) => ColoredBox(
    color: AppColors.primary,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Back to 2C Agents',
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.white,
              ),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      data.title,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.titleSmall.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Beta',
                    style: AppText.bodySmall.copyWith(
                      color: AppColors.primaryTint,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More',
              iconColor: AppColors.white,
              onSelected: (v) {
                switch (v) {
                  case 'history':
                    _openHistory();
                  case 'clear':
                    _clear();
                  case 'private':
                    Navigator.of(context)
                        .pushNamed(AgentsRoutes.resumePrivateDetails);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'history',
                  enabled: !state.chatbotLoading,
                  child: const Text('Previous chats'),
                ),
                PopupMenuItem(
                  value: 'clear',
                  enabled: !state.chatbotLoading,
                  child: const Text('Clear (start a new conversation)'),
                ),
                const PopupMenuItem(
                  value: 'private',
                  child: Text('Private profile details'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _progress(ResumeChatState state) {
    final p = state.progress!;
    if (p.steps.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        0,
      ),
      child: ResumeProgressBar(
        label: p.label,
        detail: p.shownDetail,
        steps: p.steps.length,
        current: p.current,
      ),
    );
  }

  Widget _tabs(ResumeChatState state) {
    final hasTailored = state.tailorView != null;
    Widget chip(_Tab tab, String label) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _tab == tab,
        selectedColor: AppColors.primaryTint,
        onSelected: (_) => setState(() => _tab = tab),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        0,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chip(_Tab.chat, 'Chat'),
            chip(_Tab.profile, 'Your profile'),
            if (hasTailored) chip(_Tab.tailored, 'Customised resume'),
          ],
        ),
      ),
    );
  }

  Widget _content(ResumeBuilderStore store, ResumeBuilderJson data) {
    final state = store.state;
    if (store.isOffline && state.messages.isEmpty && !state.chatbotLoading) {
      return OfflineView(
        onRetry: () => store.open(
          applyJob: widget.args.applyJobId,
          returnTo: widget.args.returnTo,
        ),
      );
    }
    switch (_tab) {
      case _Tab.chat:
        return ResumeChatView(
          state: state,
          data: data,
          isCompleting: store.isCompleting,
          isChoosing: store.isChoosing,
          isReopening: store.isReopening,
          pasteOpen: _pasteOpen,
          ctxFor: (card, isLatest) => _ctxFor(data, card, isLatest),
          onAnswer: _send,
          onFinish: () => _finish(data),
          onKeepImproving: () => _send('Keep improving'),
          onOpenPreview: _openPreview,
          onResumeChoice: (option) async {
            await store.chooseResume(option);
            if (option.action == 'finish' && mounted) unawaited(_finish(data));
          },
          onStartOption: _startOption,
          onUndo: store.undoEnd,
          onHistory: _openHistory,
        );
      case _Tab.profile:
        return Column(
          children: [
            if (state.hasStarted)
              ResumePanelHeader(
                percentage: state.profilePercentage,
                showPercentage: !state.compareOpen,
                compareOpen: state.compareOpen,
                canCompare:
                    !state.chatbotLoading && state.profileOriginal != null,
                onCompare: store.toggleCompare,
                missingHint: state.percentageMissing.isEmpty
                    ? ''
                    : 'To reach 100%: ${state.percentageMissing.map((m) => '${m.label} +${m.points}%').join(', ')}',
              ),
            Expanded(
              child: ResumeProfileTab(
                state: state,
                data: data,
                onEdit: (section, entry) => _edit(data, section, entry),
                onSave: store.saveProfile,
              ),
            ),
          ],
        );
      case _Tab.tailored:
        return Column(
          children: [
            ResumePanelHeader(
              percentage: 0,
              showPercentage: false,
              compareOpen: state.compareOpen,
              canCompare: !state.chatbotLoading && state.profile != null,
              onCompare: store.toggleCompare,
              missingHint: '',
            ),
            Expanded(
              child: ResumeTailoredTab(
                store: store,
                data: data,
                onEdit: (section, entry) => _edit(data, section, entry),
                onChooseTemplate: (card) => _chooseTemplate(card, data),
              ),
            ),
          ],
        );
    }
  }

  Widget _finishBar(ResumeBuilderStore store, ResumeBuilderJson data) =>
      DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: SizedBox(
              width: double.infinity,
              child: ResumeButton(
                label: store.isCompleting
                    ? 'Creating your resume...'
                    : 'Finish and download',
                isPrimary: true,
                isBusy: store.isCompleting,
                onPressed: store.state.chatbotLoading
                    ? null
                    : () => _finish(data),
              ),
            ),
          ),
        ),
      );

  Widget _footer(ResumeChatState state) {
    final loading = state.chatbotLoading;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: _pasteOpen
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paste your resume text',
                      style: AppText.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _paste,
                      minLines: 4,
                      maxLines: 8,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ResumeButton(
                          label: 'Cancel',
                          onPressed: () => setState(() {
                            _pasteOpen = false;
                            _paste.clear();
                          }),
                        ),
                        const SizedBox(width: 8),
                        ResumeButton(
                          label: 'Read my resume',
                          isPrimary: true,
                          onPressed: _paste.text.trim().isEmpty || loading
                              ? null
                              : _sendPaste,
                        ),
                      ],
                    ),
                  ],
                )
              : state.needsStart
              ? const SizedBox.shrink()
              : Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _message,
                        readOnly: loading,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitBox(),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText:
                              state.hasOptions() || state.pendingInput != null
                              ? 'Or type your answer...'
                              : 'Type your answer...',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Send',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: loading || _message.text.trim().isEmpty
                          ? null
                          : _submitBox,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Serves bytes the app already has to the document viewer.
class _MemoryLoader implements DocumentLoader {
  const _MemoryLoader(this.bytes);

  final Uint8List bytes;

  @override
  Future<Uint8List> load(String url) async => bytes;
}
