import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/professional/apply_check.dart';
import '../../../../services/professional/resume_apply_service.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../job_action_button.dart';
import 'tailor_match_summary.dart';
import 'tailor_sample.dart';

const String kTailorTitle = 'Job-Customised resume';
const String kTailorLoading = 'Looking at your profile for this job...';

/// What the user picked in the tailor sheet.
enum TailorChoice { customise, useExisting, dismiss }

/// Tracking value of each choice (web: `log_choice`).
String tailorChoiceLabel(TailorChoice choice, {required bool blocked}) =>
    switch (choice) {
      TailorChoice.customise => 'customise_with_navi',
      TailorChoice.useExisting => 'use_existing_resume',
      TailorChoice.dismiss => blocked ? 'close' : 'dont_apply',
    };

/// Sheet shown before applying (web: `TailorApplyJobCard`): checks how well
/// the profile matches the job and offers to customise the resume with Navi,
/// apply with the existing resume, or not apply. The job-match check and the
/// (slower) sample text load side by side.
class TailorApplySheet extends StatefulWidget {
  const TailorApplySheet({super.key, required this.jobId});

  final int jobId;

  static Future<TailorChoice?> show(
    BuildContext context, {
    required int jobId,
  }) {
    return showModalBottomSheet<TailorChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TailorApplySheet(jobId: jobId),
    );
  }

  @override
  State<TailorApplySheet> createState() => _TailorApplySheetState();
}

class _TailorApplySheetState extends State<TailorApplySheet> {
  late final ResumeApplyService _service = context.read<ResumeApplyService>();
  bool _loading = true;
  bool _sampleLoading = true;
  bool _showSample = false;
  ApplyFieldCheck? _field;
  ApplySample? _sample;

  String get _match => _field?.level ?? '';

  @override
  void initState() {
    super.initState();
    unawaited(_loadField());
    unawaited(_loadSample());
  }

  Future<void> _loadField() async {
    try {
      final check = await _service.check(
        widget.jobId,
        preview: true,
        part: 'field',
      );
      if (!mounted) return;
      setState(() => _field = check.fieldCheck);
    } on Object {
      // The buttons still show; the match summary is simply missing.
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        unawaited(
          _service.track('apply_popup_shown', {
            'job_id': widget.jobId,
            'match': _match.isEmpty ? 'unknown' : _match,
          }),
        );
      }
    }
  }

  Future<void> _loadSample() async {
    try {
      final check = await _service.check(
        widget.jobId,
        preview: true,
        part: 'sample',
      );
      if (mounted) setState(() => _sample = check.sample);
    } on Object {
      // Falls back to the plain explanation.
    } finally {
      if (mounted) setState(() => _sampleLoading = false);
    }
  }

  void _choose(TailorChoice choice) {
    unawaited(
      _service.track('apply_popup_choice', {
        'job_id': widget.jobId,
        'match': _match.isEmpty ? 'unknown' : _match,
        'choice': tailorChoiceLabel(choice, blocked: _field?.blocked ?? false),
      }),
    );
    Navigator.pop(context, choice);
  }

  @override
  Widget build(BuildContext context) {
    final field = _field;
    final blocked = field?.blocked ?? false;
    final hideSample = blocked || (field?.isNotClose ?? false);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: const Text(kTailorTitle, style: AppText.titleLarge),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text.rich(
              TextSpan(
                style: AppText.bodyMedium.copyWith(
                  color: AppColors.subtle,
                  height: 1.5,
                ),
                children: const [
                  TextSpan(text: 'Give your resume a '),
                  TextSpan(
                    text: 'job-specific makeover',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' with our AI-powered Navi Resume Builder Agent. It highlights your ',
                  ),
                  TextSpan(
                    text: 'relevant skills, experience, and qualifications',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' to match job requirements and help your application stand out.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_loading)
              const _Loading()
            else ...[
              if (field != null) TailorMatchSummary(check: field),
              if (!hideSample) ...[
                const SizedBox(height: AppSpacing.sm),
                TailorSample(
                  shown: _showSample,
                  loading: _sampleLoading,
                  sample: _sample,
                  onShow: () => setState(() => _showSample = true),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              if (!blocked) ...[
                JobActionButton(
                  label: 'Customise your resume with Navi',
                  onPressed: () => _choose(TailorChoice.customise),
                ),
                const SizedBox(height: AppSpacing.sm),
                JobActionButton(
                  label: 'Use Existing Resume',
                  style: JobActionStyle.outline,
                  onPressed: () => _choose(TailorChoice.useExisting),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              JobActionButton(
                label: blocked ? 'Close' : 'Don’t Apply',
                style: blocked
                    ? JobActionStyle.primary
                    : JobActionStyle.outline,
                onPressed: () => _choose(TailorChoice.dismiss),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: [
          CircularProgressIndicator(strokeWidth: 3),
          SizedBox(height: AppSpacing.sm),
          Text(kTailorLoading, style: AppText.bodySmall),
        ],
      ),
    );
  }
}
