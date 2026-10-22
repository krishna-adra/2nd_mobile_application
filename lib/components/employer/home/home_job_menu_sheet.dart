import 'package:flutter/material.dart';

import '../../../models/employer/home_job.dart';
import '../../../models/employer/home_job_action.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../common/employer_sheet.dart';
import 'home_menu_row.dart';

const String _kLockedAssign =
    'Upgrade to unlock the ability to add users and assign jobs';

typedef _RowText = ({IconData icon, String title, String subtitle});

_RowText _textFor(HomeJobAction action) => switch (action) {
  HomeJobAction.view => (
    icon: AppIcons.visibility,
    title: 'View job details',
    subtitle: 'Review everything candidates see',
  ),
  HomeJobAction.edit => (
    icon: AppIcons.edit,
    title: 'Edit job post',
    subtitle: 'Update role, location and compensation',
  ),
  HomeJobAction.delete => (
    icon: AppIcons.delete,
    title: 'Delete job post',
    subtitle: 'Remove this closed post for good',
  ),
  HomeJobAction.assign => (
    icon: AppIcons.personAdd,
    title: 'Assign job',
    subtitle: 'Hand this post to another user',
  ),
};

/// The actions of a job post in a bottom sheet (board App-Emp-JobMenu).
/// Resolves to the chosen [HomeJobAction], or null when dismissed.
class HomeJobMenuSheet extends StatelessWidget {
  const HomeJobMenuSheet({super.key, required this.job, required this.entries});

  final HomeJob job;
  final List<HomeJobActionEntry> entries;

  static Future<HomeJobAction?> show(
    BuildContext context, {
    required HomeJob job,
    required List<HomeJobActionEntry> entries,
  }) {
    return EmployerSheet.show<HomeJobAction>(
      context,
      builder: (_) => HomeJobMenuSheet(job: job, entries: entries),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EmployerSheet(
      title: job.title,
      subtitle: job.assignedUserName.isEmpty
          ? null
          : 'Managed by ${job.assignedUserName}',
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          children: [
            for (final (index, entry) in entries.indexed)
              HomeMenuRow(
                icon: _textFor(entry.action).icon,
                title: _textFor(entry.action).title,
                subtitle:
                    entry.isEnabled || entry.action != HomeJobAction.assign
                    ? _textFor(entry.action).subtitle
                    : _kLockedAssign,
                isEnabled: entry.isEnabled,
                hasDivider: index < entries.length - 1,
                onTap: () => Navigator.pop(context, entry.action),
              ),
          ],
        ),
      ),
    );
  }
}
