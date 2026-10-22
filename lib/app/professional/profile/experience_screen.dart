import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/profile/profile_refresh.dart';
import '../../../components/common/chips/meta_pill.dart';
import '../../../components/common/layout/empty_state.dart';
import '../../../components/professional/profile/edit_experience_sheet.dart';
import '../../../components/professional/profile/header_action_button.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/profile_sheet.dart';
import '../../../components/professional/profile/timeline_entry.dart';
import '../../../components/professional/profile/timeline_list.dart';
import '../../../models/professional/experience.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';

/// Work history as a timeline, with add and edit sheets (App-Experience board).
class ExperienceScreen extends StatelessWidget {
  const ExperienceScreen({super.key});

  Future<void> _openSheet(BuildContext context, {Experience? experience}) =>
      ProfileSheet.show<void>(
        context,
        (_) => EditExperienceSheet(experience: experience),
      );

  Widget _entry(BuildContext context, Experience e) {
    return TimelineEntry(
      title: e.jobTitle,
      subtitle: e.companyName,
      body: e.description,
      isHighlighted: e.isCurrent,
      onEdit: () => _openSheet(context, experience: e),
      pills: [
        MetaPill(label: e.period, icon: AppIcons.calendarMonth),
        if (e.location.isNotEmpty)
          MetaPill(label: e.location, icon: AppIcons.location),
        if (e.isCurrent)
          const MetaPill(
            label: 'Current',
            background: AppColors.successTint,
            foreground: AppColors.success,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final experience =
        context.watch<ProfileStore>().profile?.experience ??
        const <Experience>[];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: 'Experience',
            actions: [
              HeaderActionButton(
                icon: AppIcons.add,
                label: 'Add experience',
                filled: true,
                onPressed: () => _openSheet(context),
              ),
            ],
          ),
          Expanded(
            child: experience.isEmpty
                ? ProfileRefresh(
                    isStatic: true,
                    child: Center(
                      child: EmptyState(
                        image: AppImages.noData,
                        title: 'No experience yet',
                        message: 'Add your roles so employers can see your work history.',
                        actionLabel: 'Add experience',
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
                            for (final e in experience) _entry(context, e),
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
