import 'package:flutter/material.dart';

import '../../../../json/professional/resume_builder_json.dart';
import '../../../../models/professional/resume_builder/resume_compare.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import 'profile_section_view.dart';

/// "Changed" / "No changes" badge and the "Keep original" action over the
/// After side of a compare row.
class CompareAfterTitle extends StatelessWidget {
  const CompareAfterTitle({
    super.key,
    required this.label,
    required this.isChanged,
    required this.canRestore,
    required this.isRestoring,
    required this.isBusy,
    required this.onKeepOriginal,
  });

  final String label;
  final bool isChanged;
  final bool canRestore;
  final bool isRestoring;
  final bool isBusy;
  final VoidCallback onKeepOriginal;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: AppText.bodyMedium.copyWith(fontWeight: FontWeight.w800),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: isChanged ? AppColors.successTint : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            isChanged ? 'Changed' : 'No changes',
            style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (isChanged && canRestore)
          TextButton(
            onPressed: isBusy ? null : onKeepOriginal,
            child: Text(isRestoring ? 'Restoring…' : 'Keep original'),
          ),
      ],
    ),
  );
}

/// One Before / After pair.
class CompareRow extends StatelessWidget {
  const CompareRow({
    super.key,
    required this.before,
    required this.after,
    required this.afterTitle,
  });

  final Widget before;
  final Widget after;
  final Widget afterTitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Before',
          style: AppText.bodyMedium.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.muted,
          ),
        ),
        before,
        const SizedBox(height: 4),
        afterTitle,
        after,
      ],
    ),
  );
}

/// Compare view of the profile panel: every section as it was on the Profile
/// page (Before) next to what Navi built (After), with the changed words
/// highlighted (web `ProfileCompare`).
class ProfileCompare extends StatefulWidget {
  const ProfileCompare({
    super.key,
    required this.before,
    required this.after,
    required this.data,
    required this.onRestore,
  });

  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;
  final ResumeBuilderJson data;

  /// Puts one section back; returns an error message or null.
  final Future<String?> Function(Map<String, dynamic> params) onRestore;

  @override
  State<ProfileCompare> createState() => _ProfileCompareState();
}

class _ProfileCompareState extends State<ProfileCompare> {
  String _restoring = '';

  Future<void> _keepOriginal(String section) async {
    setState(() => _restoring = section);
    final error = await widget.onRestore({
      'section': section,
      'restore': originalOfSection(section, widget.before) ?? const [],
    });
    if (!mounted) return;
    setState(() => _restoring = '');
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final before = widget.before;
    final after = widget.after;
    if (before == null || after == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: Text(
          'Your profile is not ready to compare yet.',
          style: AppText.bodyMedium,
        ),
      );
    }
    final keys = profileChangesFromOriginal(before, after);
    final names = widget.data.sectionNames;
    return Column(
      children: [
        for (final section in widget.data.panelSections)
          CompareRow(
            before: ProfileSectionView(
              section: section,
              name: names[section]!,
              profile: before,
            ),
            afterTitle: CompareAfterTitle(
              label: 'After (Navi)',
              isChanged: isSectionChanged(section, keys, before, after),
              // volunteering is not saved on the Profile page, so it cannot be put back
              canRestore: section != 'volunteering',
              isRestoring: _restoring == section,
              isBusy: _restoring.isNotEmpty,
              onKeepOriginal: () => _keepOriginal(section),
            ),
            after: ProfileSectionView(
              section: section,
              name: names[section]!,
              profile: after,
              changedKeys: keys,
              before: before,
            ),
          ),
      ],
    );
  }
}
