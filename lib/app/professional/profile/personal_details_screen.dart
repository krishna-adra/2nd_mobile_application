import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/profile/profile_refresh.dart';
import '../../../components/common/skeleton/row_list_skeleton.dart';

import '../../../components/common/cards/surface_card.dart';
import '../../../components/professional/profile/header_action_button.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../components/professional/profile/profile_info_row.dart';
import '../../../components/professional/profile/section_label.dart';
import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import 'profile_routes.dart';

/// Read-only personal details with an edit button (App-PersonalDetails board).
class PersonalDetailsScreen extends StatelessWidget {
  const PersonalDetailsScreen({super.key});

  Widget _group(List<ProfileInfoRow> rows) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            rows[i],
          ],
        ],
      ),
    );
  }

  List<ProfileInfoRow> _contact(ProfileData p) => [
    ProfileInfoRow(icon: AppIcons.mail, label: 'Email', value: p.email),
    ProfileInfoRow(
      icon: AppIcons.phone,
      label: 'Phone',
      value: p.phone,
      emptyLabel: 'Add phone number',
    ),
    ProfileInfoRow(
      icon: AppIcons.location,
      label: 'Location',
      value: p.location,
    ),
  ];

  List<ProfileInfoRow> _work(ProfileData p) => [
    ProfileInfoRow(
      icon: AppIcons.workHistory,
      label: 'Experience',
      value:
          '${p.yearsOfExperience} ${p.yearsOfExperience == 1 ? 'year' : 'years'}',
    ),
    ProfileInfoRow(
      icon: AppIcons.flightTakeoff,
      label: 'Relocation',
      value: p.willingToRelocate == 'Yes'
          ? 'Willing to relocate'
          : 'Not willing to relocate',
    ),
    ProfileInfoRow(
      icon: AppIcons.schedule,
      label: 'Role type',
      value: p.jobType.replaceAll(',', ', '),
    ),
    ProfileInfoRow(
      icon: AppIcons.company,
      label: 'Company type',
      value: p.sector.replaceAll(',', ', '),
    ),
    ProfileInfoRow(
      icon: AppIcons.category,
      label: 'Industry',
      value: p.industrySector.replaceAll(',', ', '),
    ),
    ProfileInfoRow(
      icon: AppIcons.homeWork,
      label: 'Workplace',
      value: p.locationPreference,
    ),
    ProfileInfoRow(
      icon: AppIcons.workspace,
      label: 'Functional area',
      value: p.functionalSpecification,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileStore>().profile;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          PageHeader(
            title: 'Personal details',
            actions: [
              HeaderActionButton(
                icon: AppIcons.edit,
                label: 'Edit',
                onPressed: profile == null
                    ? null
                    : () => Navigator.pushNamed(
                        context,
                        ProfileRoutes.editPersonalDetails,
                      ),
              ),
            ],
          ),
          Expanded(
            child: profile == null
                ? const RowListSkeleton()
                : ProfileRefresh(
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.md,
                        AppSpacing.gutter,
                        AppSpacing.xl,
                      ),
                      children: [
                        const SectionLabel('Contact'),
                        _group(_contact(profile)),
                        const SizedBox(height: AppSpacing.sm),
                        const SectionLabel('Work preferences'),
                        _group(_work(profile)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
