import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/common/offline/network_error.dart';
import '../../../models/employer/pool_invite_job.dart';
import '../../../models/employer/pool_professional.dart';
import '../../../services/api/api_exception.dart';
import '../../../store/employer/pool_candidate_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../common/fields/field_frame.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';
import '../common/employer_footer_buttons.dart';
import '../common/employer_sheet.dart';
import 'pool_error_view.dart';
import 'pool_invite_job_field.dart';
import '../../common/fields/bare_input_decoration.dart';
import '../../common/fields/field_requirement.dart';

const int _kMessageLines = 6;
const int _kMessageLimit = 1000;

/// "Invite to apply" sheet (board App-Emp-PoolInvite): pick one of the
/// employer's job posts and add an optional message. Sends through
/// [PoolCandidateStore.invite] and pops `true` on success.
class PoolInviteSheet extends StatefulWidget {
  const PoolInviteSheet({super.key, required this.professional});

  final PoolProfessional professional;

  static Future<bool?> show(
    BuildContext context,
    PoolProfessional professional,
  ) {
    return EmployerSheet.show<bool>(
      context,
      builder: (_) => PoolInviteSheet(professional: professional),
    );
  }

  @override
  State<PoolInviteSheet> createState() => _PoolInviteSheetState();
}

class _PoolInviteSheetState extends State<PoolInviteSheet> {
  final _message = TextEditingController();
  List<PoolInviteJob>? _jobs;
  PoolInviteJob? _job;
  String? _loadError;
  String? _jobError;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    setState(() {
      _jobs = null;
      _loadError = null;
    });
    try {
      final jobs = await context.read<PoolCandidateStore>().inviteJobs(
        widget.professional.professionalId,
      );
      if (mounted) setState(() => _jobs = jobs);
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (mounted) setState(() => _loadError = kOfflineMessage);
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    final store = context.read<PoolCandidateStore>();
    setState(() {
      _sending = true;
      _jobError = null;
    });
    final error = await store.invite(
      professional: widget.professional,
      jobId: _job?.id,
      message: _message.text.trim(),
    );
    if (!mounted) return;
    if (error == null) {
      showToast(context, 'Invite sent');
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _sending = false;
      if (_job == null) {
        _jobError = error;
      } else {
        showToast(context, error);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ready = _jobs != null;
    return EmployerSheet(
      title: 'Invite to apply',
      footer: EmployerFooterButtons(
        primaryLabel: _sending ? 'Inviting...' : 'Invite',
        isLoading: _sending,
        onPrimary: ready && _jobs!.isNotEmpty ? _send : null,
      ),
      child: SingleChildScrollView(
        child: _loadError != null
            ? _error()
            : (ready ? _form() : const _FormSkeleton()),
      ),
    );
  }

  Widget _error() => PoolErrorView(
    title: 'Could not load your job posts',
    message: _loadError!,
    onRetry: _loadJobs,
  );

  Widget _form() {
    final jobs = _jobs!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: AppText.bodyMedium,
            children: [
              const TextSpan(text: 'Inviting '),
              TextSpan(
                text: widget.professional.professionalId,
                style: AppText.bodyMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const TextSpan(
                text: '. They get a notification and can apply with one tap.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PoolInviteJobField(
          jobs: jobs,
          selected: _job,
          errorText: _jobError,
          onChanged: (job) => setState(() => _job = job),
        ),
        const SizedBox(height: 6),
        Text(
          jobs.isEmpty
              ? 'You have no job posts to invite to yet.'
              : 'Only open job posts are listed.',
          style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppSpacing.md),
        FieldFrame(
          label: 'Why would you like this professional to apply for this job?',
          requirement: FieldRequirement.optional,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: TextField(
              controller: _message,
              minLines: _kMessageLines,
              maxLines: _kMessageLines,
              maxLength: _kMessageLimit,
              keyboardType: TextInputType.multiline,
              style: AppText.bodyLarge.copyWith(color: AppColors.heading),
              decoration: bareInputDecoration(
                hintText: 'Enter your text here...',
                hintStyle: AppText.bodyLarge.copyWith(color: AppColors.faint),
              ).copyWith(counterText: ''),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Shared with the professional for context.',
          style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

class _FormSkeleton extends StatelessWidget {
  const _FormSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading job posts',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 14),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(width: 150, height: 14),
          SizedBox(height: 6),
          SkeletonBox(height: 52, radius: 8),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: 14),
          SizedBox(height: 6),
          SkeletonBox(height: 160, radius: 8),
          SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
