import 'package:flutter/material.dart';

import '../../models/common/picked_document.dart';
import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../../utils/pick_file.dart';
import '../../validate/common/file_rules.dart';
import 'dashed_border_painter.dart';

const double _kIconTile = 56;
const double _kIconSize = 28;
const double _kTileRadius = 20;
const double _kRemoveSize = 44;
const double _kDashStroke = 2;

/// Dashed "Upload your resume" drop box from the signup story board. Shows the
/// chosen file name with a remove button once a file is picked.
class ResumeUploadBox extends StatelessWidget {
  const ResumeUploadBox({
    super.key,
    required this.rule,
    required this.file,
    required this.onChanged,
  });

  final FileRule rule;
  final PickedDocument? file;
  final ValueChanged<PickedDocument?> onChanged;

  Future<void> _handlePick(BuildContext context) async {
    final picked = await pickValidatedFile(context, rule);
    if (picked != null) onChanged(picked);
  }

  void _handleRemove() => onChanged(null);

  @override
  Widget build(BuildContext context) {
    final chosen = file;
    return Semantics(
      button: chosen == null,
      label: chosen == null ? 'Upload your resume' : 'Resume, ${chosen.name}',
      child: CustomPaint(
        foregroundPainter: const DashedBorderPainter(
          color: AppColors.borderStrong,
          radius: AppRadius.button,
          strokeWidth: _kDashStroke,
        ),
        child: Material(
          color: AppColors.white,
          borderRadius: AppRadius.buttonRadius,
          child: InkWell(
            borderRadius: AppRadius.buttonRadius,
            onTap: chosen == null ? () => _handlePick(context) : null,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: chosen == null
                  ? const _EmptyContent()
                  : _PickedContent(name: chosen.name, onRemove: _handleRemove),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Container(
            width: _kIconTile,
            height: _kIconTile,
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(_kTileRadius),
            ),
            child: const Icon(
              AppIcons.upload,
              size: _kIconSize,
              color: AppColors.heading,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Upload your resume',
            style: AppText.bodyLarge.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.heading,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'PDF only',
            style: AppText.bodyMedium.copyWith(
              fontSize: 12,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickedContent extends StatelessWidget {
  const _PickedContent({required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ExcludeSemantics(
          child: Icon(AppIcons.pdf, color: AppColors.error),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.heading,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Remove file',
          onPressed: onRemove,
          constraints: const BoxConstraints.tightFor(
            width: _kRemoveSize,
            height: _kRemoveSize,
          ),
          icon: const Icon(AppIcons.close, size: 22, color: AppColors.ink),
        ),
      ],
    );
  }
}
