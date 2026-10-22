import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/profile/profile_refresh.dart';
import '../../../components/common/chips/meta_pill.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../components/professional/profile/edit_education_sheet.dart';
import '../../../components/professional/profile/header_action_button.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/profile_sheet.dart';
import '../../../components/professional/profile/timeline_entry.dart';
import '../../../components/professional/profile/timeline_list.dart';
import '../../../models/professional/education.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';

/// Education history as a timeline, with add and edit sheets.
class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  Future<void> _openSheet(BuildContext context, {Education? education}) =>
      ProfileSheet.show<void>(
        context,
        (_) => EditEducationSheet(education: education),
      );

  Widget _entry(BuildContext context, Education e) {
    return TimelineEntry(
      title: e.degreeLevel,
      subtitle: e.specialisation.isEmpty
          ? e.instituteName
          : '${e.specialisation} · ${e.instituteName}',
      onEdit: () => _openSheet(context, education: e),
      pills: [
        if (e.period.isNotEmpty)
          MetaPill(label: e.period, icon: AppIcons.calendarMonth),
        if (e.instituteLocation.isNotEmpty)
          MetaPill(label: e.instituteLocation, icon: AppIcons.location),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final education =
        context.watch<ProfileStore>().profile?.education ?? const <Education>[];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: 'Education',
            actions: [
              HeaderActionButton(
                icon: AppIcons.add,
                label: 'Add education',
                filled: true,
                onPressed: () => _openSheet(context),
              ),
            ],
          ),
          Expanded(
            child: education.isEmpty
                ? ProfileRefresh(
                    isStatic: true,
                    child: Center(
                      child: EmptyState(
                        image: AppImages.noData,
                        title: 'No education yet',
                        message: 'Add your degrees and schools to strengthen your profile.',
                        actionLabel: 'Add education',
                        onAction: () => _openSheet(context),
                      ),
                    ),
                  )
                : ProfileRefresh(
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.gutter,
                        AppSpacing.gutter,
                        AppSpacing.xl,
                      ),
                      children: [
                        TimelineList(
                          children: [
                            for (final e in education) _entry(context, e),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
