import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/file_size.dart';
import '../../../validate/common/file_rules.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import 'dashed_border_box.dart';

const double _kRowHeight = 56;
const double _kTile = 48;

/// The attachments part of the invitation form: a dashed "Tap to choose
/// files" area (hidden at the limit) and one row per chosen file.
class InviteAttachments extends StatelessWidget {
  const InviteAttachments({
    super.key,
    required this.files,
    required this.maxFiles,
    required this.extensions,
    required this.onAdd,
    required this.onRemove,
  });

  final List<PickedDocument> files;
  final int maxFiles;
  final List<String> extensions;
  final VoidCallback onAdd;
  final ValueChanged<PickedDocument> onRemove;

  @override
  Widget build(BuildContext context) {
    final hint =
        'Only ${extensions.map((e) => '.$e').join(', ')} supported, up to $maxFiles files';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(
          label: 'Attachments',
          requirement: FieldRequirement.optional,
        ),
        const SizedBox(height: AppSpacing.xs),
        if (files.length < maxFiles) _DropArea(hint: hint, onTap: onAdd),
        for (var i = 0; i < files.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: _FileRow(
              file: files[i],
              position: i + 1,
              total: maxFiles,
              onRemove: () => onRemove(files[i]),
            ),
          ),
      ],
    );
  }
}

class _DropArea extends StatelessWidget {
  const _DropArea({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Choose files to attach. $hint',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadius.buttonRadius,
        onTap: onTap,
        child: DashedBorderBox(
          color: AppColors.muted,
          radius: AppRadius.button,
          background: AppColors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.gutter,
            ),
            child: Row(
              children: [
                Container(
                  width: _kTile,
                  height: _kTile,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: AppRadius.controlRadius,
                  ),
                  child: const Icon(
                    AppIcons.upload,
                    size: 26,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tap to choose files',
                        style: AppText.labelLarge.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: AppText.bodySmall.copyWith(
                          height: 1.4,
                          color: AppColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.position,
    required this.total,
    required this.onRemove,
  });

  final PickedDocument file;
  final int position;
  final int total;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final type = fileExtension(file.name).toUpperCase();
    return Container(
      constraints: const BoxConstraints(minHeight: _kRowHeight),
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.buttonRadius,
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Row(
        children: [
          const ExcludeSemantics(
            child: Icon(
              AppIcons.description,
              size: 22,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelLarge.copyWith(fontSize: 13),
                ),
                Text(
                  '$type - ${formatFileSize(file.size)} - $position of $total',
                  style: AppText.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove ${file.name}',
            onPressed: onRemove,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            icon: const Icon(AppIcons.close, size: 22, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
