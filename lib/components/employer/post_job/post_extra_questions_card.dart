import 'package:flutter/material.dart';

import '../../common/fields/field_requirement.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/employer/create_job_validator.dart';
import '../../common/cards/surface_card.dart';
import '../../professional/jobs/job_action_button.dart';
import 'post_text_area.dart';

const double _kNumberSize = 24;

/// Up to three extra questions applicants must answer (web:
/// `add_delete_textbox`). A written question is added with the button; the
/// writing box and button disappear once three are added.
class PostExtraQuestionsCard extends StatefulWidget {
  const PostExtraQuestionsCard({
    super.key,
    required this.questions,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> questions;
  final ValueChanged<String> onAdd;
  final ValueChanged<int> onRemove;

  @override
  State<PostExtraQuestionsCard> createState() => _PostExtraQuestionsCardState();
}

class _PostExtraQuestionsCardState extends State<PostExtraQuestionsCard> {
  final TextEditingController _draft = TextEditingController();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  void _handleAdd() {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    _draft.clear();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.questions.length;
    final isFull = count >= kMaxPreScreenQuestions;
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Additional questions',
                  style: AppText.titleSmall.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$count of $kMaxPreScreenQuestions added',
                style: AppText.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.subtle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Ask anything you want answered up front, such as visa requirements or references.',
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.subtle,
            ),
          ),
          for (var i = 0; i < count; i++) ...[
            const SizedBox(height: 10),
            _QuestionRow(
              number: i + 1,
              text: widget.questions[i],
              onRemove: () => widget.onRemove(i),
            ),
          ],
          if (!isFull) ...[
            const SizedBox(height: AppSpacing.md),
            PostTextArea(
              controller: _draft,
              label: 'New question',
              requirement: FieldRequirement.optional,
              hint: 'Enter an additional question for professionals to answer',
              minLines: 3,
              onChanged: (_) {},
            ),
            const SizedBox(height: AppSpacing.sm),
            JobActionButton(
              label: 'Add question',
              style: JobActionStyle.outline,
              icon: AppIcons.add,
              onPressed: _handleAdd,
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({
    required this.number,
    required this.text,
    required this.onRemove,
  });

  final int number;
  final String text;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        4,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _kNumberSize,
            height: _kNumberSize,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: AppText.bodySmall.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                text,
                style: AppText.bodyLarge.copyWith(fontSize: 13),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Remove question $number',
            onPressed: onRemove,
            icon: const Icon(AppIcons.delete, size: 20, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
