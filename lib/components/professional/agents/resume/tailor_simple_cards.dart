import 'package:flutter/material.dart';

import '../../../../models/professional/resume_builder/tailor_models.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import 'resume_button.dart';
import 'tailor_card_context.dart';

Widget _row(Widget info, Widget action) => Container(
  margin: const EdgeInsets.only(top: 8),
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [info, const SizedBox(height: 8), action],
  ),
);

Widget _title(String title, String meta) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(title, style: AppText.titleSmall),
    if (meta.isNotEmpty) Text(meta, style: AppText.bodySmall),
  ],
);

/// Which resume to customise from: the Original or the Generated resume.
class TailorSourceCard extends StatelessWidget {
  const TailorSourceCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    if (!ctx.isLatest) return const SizedBox.shrink();
    return Column(
      children: [
        for (final r in cardList(card, 'resumes'))
          _row(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title('${r['title']}', '${r['note'] ?? ''}'),
                Text(
                  [
                    r['name'],
                    r['date'],
                  ].where((e) => e != null && '$e'.isNotEmpty).join(' · '),
                  style: AppText.bodySmall,
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ResumeButton(
                  label: 'Preview this resume',
                  onPressed: () =>
                      ctx.onPreviewSource('${r['key']}', '${r['name'] ?? ''}'),
                ),
                ResumeButton(
                  label: 'Use this resume',
                  isPrimary: true,
                  onPressed: ctx.busy
                      ? null
                      : () => ctx.tailor.source('${r['key']}', '${r['title']}'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The job is in a different field than the profile.
class TailorMismatchCard extends StatelessWidget {
  const TailorMismatchCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    if (!ctx.isLatest) return const SizedBox.shrink();
    final request = card['request'] is Map<String, dynamic>
        ? card['request'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ResumeButton(
            label: 'Yes, continue',
            isPrimary: true,
            onPressed: ctx.busy
                ? null
                : () => ctx.tailor.target({
                    ...request,
                    'domain_ok': true,
                    'label': card['label'],
                  }, label: '${card['label'] ?? ''}'),
          ),
          ResumeButton(
            label: 'No, use another job',
            onPressed: ctx.busy
                ? null
                : () => ctx.tailor.target({'kind': 'mismatch_no'}),
          ),
        ],
      ),
    );
  }
}

/// The 3 best-suited jobs on 2ndCareers.
class TailorJobsCard extends StatelessWidget {
  const TailorJobsCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    if (!ctx.isLatest) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final job in cardList(card, 'jobs'))
          _row(
            _title(
              '${job['title']}',
              [
                job['company'],
                job['location'],
              ].where((e) => e != null && '$e'.isNotEmpty).join(' · '),
            ),
            ResumeButton(
              label: 'Customise for this job',
              isPrimary: true,
              onPressed: ctx.busy
                  ? null
                  : () => ctx.tailor.target({
                      'kind': 'job',
                      'job_id': job['job_id'],
                    }, label: '${job['title']}'),
            ),
          ),
        const SizedBox(height: 8),
        ResumeButton(
          label: 'None of these',
          onPressed: ctx.busy ? null : ctx.tailor.noneOfThese,
        ),
      ],
    );
  }
}

/// Two customised resumes are kept already: choose which one to replace.
class TailorReplaceCard extends StatelessWidget {
  const TailorReplaceCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    if (!ctx.isLatest) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final v in cardList(
          card,
          'versions',
        ).map(TailoredVersion.fromJson))
          _row(
            _title(v.title, v.created.isEmpty ? '' : 'Created ${v.created}'),
            ResumeButton(
              label: 'Replace This Resume',
              onPressed: ctx.busy ? null : () => ctx.tailor.replace(v),
            ),
          ),
        const SizedBox(height: 8),
        ResumeButton(
          label: 'Cancel',
          onPressed: ctx.busy ? null : ctx.tailor.cancelReplace,
        ),
      ],
    );
  }
}

/// After Cancel in the replace card.
class TailorCancelledCard extends StatelessWidget {
  const TailorCancelledCard({super.key, required this.ctx});

  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    if (!ctx.isLatest) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ResumeButton(
            label: 'Return to All Jobs',
            onPressed: ctx.busy ? null : ctx.onReturnJobs,
          ),
          ResumeButton(
            label: 'Customise for a Different Role',
            onPressed: ctx.busy ? null : ctx.tailor.differentRole,
          ),
        ],
      ),
    );
  }
}

/// The domain does not match the profile: add the missing experience or try
/// another way.
class TailorDomainGapCard extends StatelessWidget {
  const TailorDomainGapCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    if (!ctx.isLatest) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ResumeButton(
            label: 'Yes, add experience',
            isPrimary: true,
            onPressed: ctx.busy
                ? null
                : () => ctx.tailor.addExperience('${card['domain']}'),
          ),
          ResumeButton(
            label: 'No, try another way',
            onPressed: ctx.busy ? null : ctx.tailor.choices,
          ),
        ],
      ),
    );
  }
}

/// The saved customised resume: pick a look and download, apply with it, or
/// customise for another job.
class TailoredResumeCard extends StatelessWidget {
  const TailoredResumeCard({super.key, required this.card, required this.ctx});

  final Map<String, dynamic> card;
  final TailorCardContext ctx;

  @override
  Widget build(BuildContext context) {
    final path = '${card['path'] ?? ''}';
    if (path.isEmpty) return const SizedBox.shrink();
    final pages = card['pages'] is num ? (card['pages'] as num).toInt() : 0;
    final canBack = ctx.onBackToJob != null;
    final target = '${card['target_title'] ?? ''}';
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Resume customised for $target', style: AppText.titleSmall),
          if (pages > 0)
            Text(
              '$pages page${pages > 1 ? 's' : ''}',
              style: AppText.bodySmall,
            ),
          const SizedBox(height: 8),
          if (!ctx.isLatest)
            ResumeButton(
              label: 'Open preview',
              onPressed: () => ctx.onOpenPreview(path, target),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ResumeButton(
                  label: 'Choose Resume Template',
                  isPrimary: true,
                  onPressed: ctx.busy ? null : () => ctx.onChooseTemplate(card),
                ),
                if (canBack)
                  ResumeButton(
                    label: 'Apply with this Customised Resume',
                    isPrimary: true,
                    onPressed: ctx.busy ? null : () => ctx.onBackToJob!(card),
                  )
                else if (ctx.onReturnJobs != null)
                  ResumeButton(
                    label: 'Return to All Jobs',
                    isPrimary: true,
                    onPressed: ctx.busy ? null : ctx.onReturnJobs,
                  ),
                ResumeButton(
                  label: 'Customise for another job',
                  onPressed: ctx.busy ? null : ctx.tailor.choices,
                ),
              ],
            ),
          if (ctx.isLatest) ...[
            const SizedBox(height: 8),
            Text(
              'Choose Resume Template: see your resume in each template and download the one you like.\n'
              '${canBack ? 'Apply with this Customised Resume: return to the job and apply with this resume.\n' : ''}'
              'Customise for another job: make a separate resume for a different job.',
              style: AppText.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
