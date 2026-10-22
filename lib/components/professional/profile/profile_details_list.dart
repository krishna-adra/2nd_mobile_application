import 'package:flutter/material.dart';

import '../../../app/professional/profile/profile_routes.dart';
import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/cards/surface_card.dart';
import '../tour/tour_keys.dart';
import 'profile_nav_row.dart';

const int _kSummaryLimit = 60;

String _clip(String text) => text.length <= _kSummaryLimit
    ? text
    : '${text.substring(0, _kSummaryLimit).trimRight()}…';

/// "2 roles · Plumber"; reads the first entry only when there is one.
String _experienceSummary(ProfileData p) {
  if (p.experience.isEmpty) return 'Not added yet';
  final count = p.experience.length;
  return '$count ${count == 1 ? 'role' : 'roles'} · ${p.experience.first.jobTitle}';
}

typedef _Row = ({
  IconData icon,
  String title,
  String summary,
  Color color,
  Color background,
  String? route,
  bool isEmpty,
});

/// The "Your details" card: one row per profile section. Rows without a route
/// (video intro) call [onUnavailable] because their upload needs a package the
/// app does not ship yet.
class ProfileDetailsList extends StatelessWidget {
  const ProfileDetailsList({
    super.key,
    required this.profile,
    required this.onUnavailable,
  });

  final ProfileData profile;
  final VoidCallback onUnavailable;

  List<_Row> _rows() {
    final p = profile;
    String pick(bool isEmpty, String whenEmpty, String filled) =>
        isEmpty ? whenEmpty : filled;
    return [
      (
        icon: AppIcons.badge,
        title: 'Personal details',
        summary: 'Email, location, preferences',
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.personalDetails,
        isEmpty: false,
      ),
      (
        icon: AppIcons.person,
        title: 'About',
        summary: pick(
          p.about.isEmpty,
          'Short professional summary',
          _clip(p.about),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.about,
        isEmpty: false,
      ),
      (
        icon: AppIcons.workHistory,
        title: 'Experience',
        summary: _experienceSummary(p),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.experience,
        isEmpty: p.experience.isEmpty,
      ),
      (
        icon: AppIcons.school,
        title: 'Education',
        summary: pick(
          p.education.isEmpty,
          'Not added yet',
          _clip(p.education.map((e) => e.degreeLevel).join(', ')),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.education,
        isEmpty: p.education.isEmpty,
      ),
      (
        icon: AppIcons.psychology,
        title: 'Skills',
        summary: pick(
          p.skills.isEmpty,
          'Not added yet',
          _clip(p.skills.map((s) => s.name).join(', ')),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.skills,
        isEmpty: p.skills.isEmpty,
      ),
      (
        icon: AppIcons.preferences,
        title: 'Preferences',
        summary: pick(
          p.preferences.isEmpty,
          'Not added yet',
          _clip(p.preferences),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.preferences,
        isEmpty: p.preferences.isEmpty,
      ),
      (
        icon: AppIcons.video,
        title: 'Video intro',
        summary: pick(
          p.videoName.isEmpty,
          'Share a short introduction',
          p.videoName,
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: null,
        isEmpty: p.videoName.isEmpty,
      ),
      (
        icon: AppIcons.language,
        title: 'Languages',
        summary: pick(
          p.languages.isEmpty,
          'Not added yet',
          _clip(p.languages.map((l) => l.name).join(', ')),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.languages,
        isEmpty: p.languages.isEmpty,
      ),
      (
        icon: AppIcons.link,
        title: 'Social links',
        summary: pick(
          p.socialLinks.isEmpty,
          'LinkedIn, website',
          _clip(p.socialLinks.map((l) => l.title).join(', ')),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.socialLinks,
        isEmpty: p.socialLinks.isEmpty,
      ),
      (
        icon: AppIcons.info,
        title: 'Additional info',
        summary: pick(
          p.additionalInfo.isEmpty,
          'Awards, certifications, volunteering',
          _clip(p.additionalInfo.map((i) => i.title).join(', ')),
        ),
        color: AppColors.primary,
        background: AppColors.primaryTint,
        route: ProfileRoutes.additionalInfo,
        isEmpty: p.additionalInfo.isEmpty,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            ProfileNavRow(
              key: rows[i].route == ProfileRoutes.preferences
                  ? TourKeys.profilePreferences
                  : null,
              icon: rows[i].icon,
              title: rows[i].title,
              summary: rows[i].summary,
              color: rows[i].color,
              background: rows[i].background,
              showAdd:
                  rows[i].isEmpty &&
                  rows[i].route != ProfileRoutes.personalDetails,
              onTap: rows[i].route == null
                  ? onUnavailable
                  : () => Navigator.pushNamed(context, rows[i].route!),
            ),
          ],
        ],
      ),
    );
  }
}
