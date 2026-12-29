import 'package:flutter/material.dart';

import '../../../../models/professional/apply_check.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../common/chips/meta_pill.dart';

const String kStillApplyQuestion = 'Do you still want to apply for this job?';

const List<(String status, String title)> _groups = [
  ('met', 'Met'),
  ('partly', 'Partly met'),
  ('missing', 'Missing'),
];

/// Job-match summary of the tailor sheet (web: `TailoredMatchSummary`): a
/// match tag, one short line, then what the job asks for grouped as Met /
/// Partly met / Missing with the resume evidence. An older backend sends only
/// missing items, shown as small tags.
class TailorMatchSummary extends StatelessWidget {
  const TailorMatchSummary({super.key, required this.check});

  final ApplyFieldCheck check;

  @override
  Widget build(BuildContext context) {
    final good = check.level == kMatchGood;
    final tint = switch (check.level) {
      kMatchGood => (AppColors.successTint, AppColors.success),
      kMatchNone => (AppColors.errorTint, AppColors.error),
      _ => (AppColors.warningTint, AppColors.warning),
    };
    final breakdown = check.requirements;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: good ? AppColors.successTint : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetaPill(
            label: check.tagText,
            background: tint.$1,
            foreground: tint.$2,
          ),
          if (check.message.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(check.message, style: AppText.bodyMedium),
          ],
          for (final (status, title) in _groups)
            if (check.withStatus(status).isNotEmpty)
              _Group(
                title: '$title (${check.withStatus(status).length})',
                items: check.withStatus(status),
              ),
          if (breakdown.isEmpty && check.missing.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [for (final m in check.missing) MetaPill(label: m)],
            ),
          ],
          if (check.isNotClose && !check.blocked) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              kStillApplyQuestion,
              style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.items});

  final String title;
  final List<ApplyRequirement> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.labelLarge.copyWith(fontWeight: FontWeight.w700),
          ),
          for (final r in items)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ${r.text}', style: AppText.bodyMedium),
                  if (r.evidence.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.sm),
                      child: Text(
                        'Your resume: ${r.evidence}',
                        style: AppText.bodySmall.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
