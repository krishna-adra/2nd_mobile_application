import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/pick_file.dart';
import '../../../validate/common/file_rules.dart';

const double _kMinHeight = 56;
const double _kRemoveSize = 44;

/// A field that opens the file chooser. Empty it shows [label] and [hint];
/// with a file it shows the name and a remove button. Rejected files are
/// reported with a toast and never reach [onChanged].
class FilePickButton extends StatelessWidget {
  const FilePickButton({
    super.key,
    required this.label,
    required this.rule,
    required this.file,
    required this.onChanged,
    this.hint = '',
    this.errorText,
  });

  final String label;
  final String hint;
  final FileRule rule;
  final PickedDocument? file;
  final ValueChanged<PickedDocument?> onChanged;
  final String? errorText;

  Future<void> _handlePick(BuildContext context) async {
    final picked = await pickValidatedFile(context, rule);
    if (picked != null) onChanged(picked);
  }

  void _handleRemove() => onChanged(null);

  @override
  Widget build(BuildContext context) {
    final chosen = file;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: chosen == null,
          label: chosen == null ? label : '$label, ${chosen.name}',
          child: Material(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.controlRadius,
              side: BorderSide(
                color: errorText == null
                    ? AppColors.borderStrong
                    : AppColors.error,
              ),
            ),
            child: InkWell(
              borderRadius: AppRadius.controlRadius,
              onTap: chosen == null ? () => _handlePick(context) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _kMinHeight),
                child: Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.md),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          chosen == null ? AppIcons.upload : AppIcons.pdf,
                          color: chosen == null
                              ? AppColors.primary
                              : AppColors.error,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              chosen?.name ?? label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.bodyLarge.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (chosen == null && hint.isNotEmpty)
                              Text(hint, style: AppText.bodySmall),
                          ],
                        ),
                      ),
                      if (chosen != null)
                        IconButton(
                          tooltip: 'Remove file',
                          onPressed: _handleRemove,
                          constraints: const BoxConstraints.tightFor(
                            width: _kRemoveSize,
                            height: _kRemoveSize,
                          ),
                          icon: const Icon(
                            AppIcons.close,
                            size: 22,
                            color: AppColors.ink,
                          ),
                        )
                      else
                        const SizedBox(width: AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xxs,
              left: AppSpacing.xs,
            ),
            child: Text(
              errorText!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
