import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/common/file_rules.dart';
import '../../common/buttons/file_pick_button.dart';

/// Resume choice in the apply sheet: the saved resume (when there is one) or a
/// newly picked PDF, like the web's "use existing resume" switch.
class JobApplyResume extends StatelessWidget {
  const JobApplyResume({
    super.key,
    required this.savedName,
    required this.useSaved,
    required this.file,
    required this.onUseSavedChanged,
    required this.onFileChanged,
    this.errorText,
  });

  final String savedName;
  final bool useSaved;
  final PickedDocument? file;
  final ValueChanged<bool> onUseSavedChanged;
  final ValueChanged<PickedDocument?> onFileChanged;
  final String? errorText;

  void _handleUseSaved() => onUseSavedChanged(true);

  void _handleUseNew() => onUseSavedChanged(false);

  @override
  Widget build(BuildContext context) {
    final hasSaved = savedName.isNotEmpty;
    if (hasSaved && useSaved) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SavedResumeRow(name: savedName),
          TextButton(
            onPressed: _handleUseNew,
            child: const Text('Upload a different resume'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilePickButton(
          label: 'Upload your resume',
          hint: 'PDF, max ${kDocumentMaxMegabytes}MB',
          rule: FileRules.applyDocument,
          file: file,
          onChanged: onFileChanged,
          errorText: errorText,
        ),
        if (hasSaved)
          TextButton(
            onPressed: _handleUseSaved,
            child: const Text('Use my saved resume'),
          ),
      ],
    );
  }
}

class _SavedResumeRow extends StatelessWidget {
  const _SavedResumeRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Row(
        children: [
          const ExcludeSemantics(
            child: Icon(AppIcons.pdf, color: AppColors.primaryDark),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              name,
              style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const ExcludeSemantics(
            child: Icon(AppIcons.checkCircle, color: AppColors.success),
          ),
        ],
      ),
    );
  }
}
