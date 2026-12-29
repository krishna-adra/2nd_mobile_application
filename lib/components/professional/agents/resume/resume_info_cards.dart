import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_text.dart';
import 'resume_button.dart';
import 'tailor_card_context.dart';

/// The "Profile check" summary Navi shows at the end: each part of the
/// profile done or not yet, what changed, and what is missing (web
/// `ProfileCheckCard`). Its Add now / Later buttons are the message options.
class ProfileCheckCard extends StatelessWidget {
  const ProfileCheckCard({super.key, required this.card});

  final Map<String, dynamic> card;

  @override
  Widget build(BuildContext context) {
    final items = cardList(card, 'items');
    if (items.isEmpty) return const SizedBox.shrink();
    final updated = (card['updated'] as List? ?? const [])
        .map((e) => '$e')
        .toList();
    final unconfirmed = card['unconfirmed'];
    final question = '${card['question'] ?? ''}';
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
          Text(
            '${card['title'] ?? 'Profile check'}',
            style: AppText.titleSmall,
          ),
          for (final item in items)
            Semantics(
              label: item['ok'] == true ? 'done' : 'not done yet',
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${item['ok'] == true ? '✓' : '○'} ${item['label']} — ${item['note']}'
                  '${item['optional'] == true && item['ok'] != true ? ' (add it now?)' : ''}'
                  '${item['updated'] == true ? ' · Updated' : ''}',
                  style: AppText.bodyMedium.copyWith(
                    color: item['ok'] == true
                        ? AppColors.success
                        : AppColors.ink,
                  ),
                ),
              ),
            ),
          if (updated.isNotEmpty)
            Text(
              'Updated in this conversation: ${updated.join(', ')}.',
              style: AppText.bodySmall,
            ),
          if (unconfirmed is num && unconfirmed > 0)
            Text(
              '$unconfirmed item(s) from your resume still need your confirmation.',
              style: AppText.bodySmall,
            ),
          if (question.isNotEmpty)
            Text(
              question,
              style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
            ),
        ],
      ),
    );
  }
}

/// The resume preview Navi shows in the chat: open the preview (the looks,
/// then download) or keep improving. Only the latest preview keeps its buttons.
class ResumePreviewCard extends StatelessWidget {
  const ResumePreviewCard({
    super.key,
    required this.card,
    required this.data,
    required this.isLatest,
    required this.disabled,
    required this.onFinish,
    required this.onKeepImproving,
    required this.onOpenPreview,
  });

  final Map<String, dynamic> card;
  final ResumeBuilderJson data;
  final bool isLatest;
  final bool disabled;
  final VoidCallback onFinish;
  final VoidCallback onKeepImproving;
  final void Function(String path) onOpenPreview;

  @override
  Widget build(BuildContext context) {
    final path = '${card['path'] ?? ''}';
    if (path.isEmpty) return const SizedBox.shrink();
    final pages = card['pages'] is num ? (card['pages'] as num).toInt() : 0;
    final shortLines = card['short_line_roles'] is num
        ? (card['short_line_roles'] as num).toInt()
        : 0;
    final look = data.templateNames[card['template']];
    final meta = [
      if (look != null) '$look layout',
      if (pages > 0) '$pages page${pages > 1 ? 's' : ''}',
      if (shortLines > 0) '$shortLines earlier role(s) as a short line',
    ].join(' · ');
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
          Row(
            children: [
              const Icon(Icons.picture_as_pdf_rounded, color: AppColors.action),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your resume preview',
                      style: AppText.titleSmall,
                    ),
                    if (meta.isNotEmpty) Text(meta, style: AppText.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (isLatest)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ResumeButton(
                  label: 'Open Preview',
                  isPrimary: true,
                  onPressed: disabled ? null : onFinish,
                ),
                ResumeButton(
                  label: 'Keep Improving',
                  onPressed: disabled ? null : onKeepImproving,
                ),
              ],
            )
          else
            ResumeButton(
              label: 'Open preview',
              onPressed: () => onOpenPreview(path),
            ),
        ],
      ),
    );
  }
}

/// "Step 2 of 7: Education" with a segment per step (web `ResumeProgress`).
class ResumeProgressBar extends StatelessWidget {
  const ResumeProgressBar({
    super.key,
    required this.label,
    required this.detail,
    required this.steps,
    required this.current,
  });

  final String label;
  final String detail;
  final int steps;
  final int current;

  @override
  Widget build(BuildContext context) => Semantics(
    label: detail.isEmpty ? label : '$label, $detail',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (detail.isNotEmpty) Text(detail, style: AppText.bodySmall),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < steps; i++)
              Expanded(
                child: Container(
                  height: 5,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: i < current
                        ? AppColors.success
                        : i == current
                        ? AppColors.primary
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
