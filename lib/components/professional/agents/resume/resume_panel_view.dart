import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_chat_state.dart';
import '../../../../store/professional/resume_builder_store.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'profile_compare.dart';
import 'profile_section_view.dart';
import 'resume_button.dart';
import 'tailored_compare.dart';
import 'tailored_panel.dart';

/// The "Your profile" tab: the live profile section by section, or its
/// Compare view (web `ResumeProfilePanel`).
class ResumeProfileTab extends StatelessWidget {
  const ResumeProfileTab({
    super.key,
    required this.state,
    required this.data,
    required this.onEdit,
    required this.onSave,
  });

  final ResumeChatState state;
  final ResumeBuilderJson data;
  final ProfileEditCallback onEdit;
  final Future<String?> Function(Map<String, dynamic> params) onSave;

  @override
  Widget build(BuildContext context) {
    if (!state.hasStarted) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: state.chatbotLoading
            ? const Center(child: CircularProgressIndicator())
            : Text(data.emptyPanel, style: AppText.bodyMedium),
      );
    }
    final profile = state.profile!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        if (state.compareOpen)
          ProfileCompare(
            before: state.profileOriginal,
            after: profile,
            data: data,
            onRestore: onSave,
          )
        else ...[
          if (state.missingSections.isNotEmpty || state.unconfirmedCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                '${state.missingSections.isEmpty ? '' : 'Still missing: ${state.missingSections.join(', ')}. '}'
                '${state.unconfirmedCount > 0 ? '${state.unconfirmedCount} item(s) from your resume are waiting for your confirmation.' : ''}',
                style: AppText.bodyMedium.copyWith(color: AppColors.warning),
              ),
            ),
          for (final section in data.panelSections)
            ProfileSectionView(
              section: section,
              name: data.sectionNames[section]!,
              profile: profile,
              onEdit: onEdit,
            ),
        ],
      ],
    );
  }
}

/// The "Customised resume" tab: the customised resume of the job, or its
/// Compare view.
class ResumeTailoredTab extends StatelessWidget {
  const ResumeTailoredTab({
    super.key,
    required this.store,
    required this.data,
    required this.onEdit,
    required this.onChooseTemplate,
  });

  final ResumeBuilderStore store;
  final ResumeBuilderJson data;
  final ProfileEditCallback onEdit;
  final void Function(Map<String, dynamic> card) onChooseTemplate;

  @override
  Widget build(BuildContext context) {
    final state = store.state;
    final view = state.tailorView;
    if (view == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: Text(
          'Your customised resume will show here.',
          style: AppText.bodyMedium,
        ),
      );
    }
    void choose() => onChooseTemplate({
      'version_id': view.versionKey,
      'target_title': view.targetTitle,
    });
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      children: [
        if (state.compareOpen)
          TailoredCompare(
            original: store.tailorBackup?.view,
            view: view,
            profile: state.profile,
            profileOriginal: store.tailorBackup?.profile,
            data: data,
            onRestore: store.saveProfile,
            onDownload: choose,
          )
        else
          TailoredPanel(
            view: view,
            data: data,
            profile: state.profile,
            onDownload: choose,
            onEdit: onEdit,
          ),
      ],
    );
  }
}

/// The header of the profile / customised tab: completeness chip and the
/// Compare toggle.
class ResumePanelHeader extends StatelessWidget {
  const ResumePanelHeader({
    super.key,
    required this.percentage,
    required this.showPercentage,
    required this.compareOpen,
    required this.canCompare,
    required this.onCompare,
    required this.missingHint,
  });

  final int percentage;
  final bool showPercentage;
  final bool compareOpen;
  final bool canCompare;
  final VoidCallback onCompare;
  final String missingHint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.xs,
      AppSpacing.gutter,
      0,
    ),
    child: Row(
      children: [
        if (showPercentage) ...[
          Tooltip(
            message: missingHint,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.successTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$percentage% complete',
                style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text('Updating live', style: AppText.bodySmall),
        ],
        const Spacer(),
        ResumeButton(
          label: compareOpen ? 'Back to profile' : 'Compare',
          isPrimary: compareOpen,
          onPressed: canCompare ? onCompare : null,
        ),
      ],
    ),
  );
}
