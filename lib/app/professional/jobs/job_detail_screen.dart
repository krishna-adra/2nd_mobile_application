import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/skeleton/job_detail_skeleton.dart';
import '../../../components/professional/jobs/job_detail_actions.dart';
import '../../../components/professional/jobs/job_detail_body.dart';
import '../../../components/professional/jobs/job_detail_header.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../models/professional/job.dart';
import '../../../services/professional/resume_apply_service.dart';
import '../../../store/professional/job_detail_store.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../stylesheet/app_colors.dart';
import 'job_actions.dart';

const Duration _kFade = Duration(milliseconds: 200);

/// Full job detail. Opens on the job skeleton straight away and fetches the
/// complete job once (the card's [seed] only lends recommendation context).
/// Only a job opened from the Recommended list ([source]) shows the "why
/// recommended" section, loads its hint and offers Not interested, as on the web.
class JobDetailScreen extends StatefulWidget {
  const JobDetailScreen({
    super.key,
    required this.jobId,
    this.seed,
    this.source,
  });

  final int jobId;
  final Job? seed;
  final JobsTab? source;

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  String _appliedResume = '';

  bool get _isRecommendedSource => widget.source == JobsTab.recommended;

  bool _wantsHint(Job? job) =>
      _isRecommendedSource && job != null && job.isAiRecommended;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    if (widget.source == JobsTab.applied) unawaited(_loadAppliedResume());
  }

  /// Applied tab: the resume file this application was made with.
  Future<void> _loadAppliedResume() async {
    final name = await context.read<ResumeApplyService>().usedResume(
      widget.jobId,
    );
    if (mounted && name.isNotEmpty) setState(() => _appliedResume = name);
  }

  Future<void> _load() async {
    if (!mounted) return;
    final store = context.read<JobDetailStore>();
    final seed = widget.seed;
    final hint = _wantsHint(seed) ? store.loadHint(seed!) : null;
    await store.load(widget.jobId, seed: seed);
    final job = store.job(widget.jobId);
    if (hint == null && mounted && _wantsHint(job)) {
      await store.loadHint(job!);
    }
    await hint;
  }

  /// Pull-to-refresh: refetches the job (and its hint) in place.
  Future<void> _pull() async {
    final store = context.read<JobDetailStore>();
    await store.refresh(widget.jobId);
    final job = store.job(widget.jobId);
    if (_wantsHint(job)) {
      await store.loadHint(job!, force: true);
    }
  }

  Future<void> _dismiss(Job job) async {
    final sent = await JobActions.notInterested(context, job);
    if (sent && mounted) Navigator.pop(context);
  }

  void _back() => Navigator.pop(context);

  Widget _error(String message) => SafeArea(
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: BackButton(onPressed: _back),
        ),
        Expanded(
          child: RefreshableState(
            onRefresh: _load,
            child: LoadErrorView(message: message, onRetry: _load),
          ),
        ),
      ],
    ),
  );

  Widget _loaded(JobDetailStore store, Job job) => Column(
    children: [
      JobDetailHeader(job: job, onBack: _back),
      Expanded(
        child: AppRefresh(
          onRefresh: _pull,
          failure: () => store.refreshError,
          child: JobDetailBody(
            job: job,
            hint: store.hintOf(job.id),
            isRecommendedSource: _isRecommendedSource,
            appliedResume: _appliedResume,
          ),
        ),
      ),
      // A bottom bar (not part of the body) keeps floating toasts above the Apply button.
      JobDetailActions(
        job: job,
        source: widget.source,
        isApplying: store.isApplying(job.id),
        isSaving: store.isSaving(job.id),
        onApply: () => JobActions.apply(
          context,
          job,
          fromRecommended: _isRecommendedSource,
        ),
        onNotInterested: () => _dismiss(job),
        onSave: () => JobActions.save(
          context,
          job,
          fromRecommended: _isRecommendedSource,
        ),
        onShare: () => JobActions.share(context, job),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final store = context.watch<JobDetailStore>();
    final job = store.job(widget.jobId);
    final error = store.errorOf(widget.jobId);
    final Widget body;
    if (job != null) {
      body = KeyedSubtree(
        key: const ValueKey('job-loaded'),
        child: _loaded(store, job),
      );
    } else if (error != null) {
      body = KeyedSubtree(
        key: const ValueKey('job-error'),
        child: _error(error),
      );
    } else {
      body = KeyedSubtree(
        key: const ValueKey('job-skeleton'),
        child: JobDetailSkeleton(onBack: _back),
      );
    }
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kFade;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: AnimatedSwitcher(duration: duration, child: body),
    );
  }
}
