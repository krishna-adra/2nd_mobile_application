import 'package:flutter/widgets.dart';

import '../../common/app_routes.dart';
import '../notifications/notifications_screen.dart';
import '../../common/offline/offline_screen.dart';
import 'about_screen.dart';
import 'additional_info_screen.dart';
import 'education_screen.dart';
import 'experience_screen.dart';
import 'languages_screen.dart';
import 'personal_details_edit_screen.dart';
import 'personal_details_screen.dart';
import 'preferences_screen.dart';
import 'skills_screen.dart';
import 'social_links_screen.dart';

/// Route names for the profile sections and the Offline page.
abstract final class ProfileRoutes {
  static const personalDetails = '/profile/personal-details';
  static const editPersonalDetails = '/profile/personal-details/edit';
  static const about = '/profile/about';
  static const experience = '/profile/experience';
  static const education = '/profile/education';
  static const skills = '/profile/skills';
  static const preferences = '/profile/preferences';
  static const languages = '/profile/languages';
  static const socialLinks = '/profile/social-links';
  static const additionalInfo = '/profile/additional-info';
  static const offline = '/offline';
}

/// Routes owned by Profile and Notifications.
/// Returns null when [settings] is not one of them.
Widget? buildProfileRoute(RouteSettings settings) => switch (settings.name) {
  AppRoutes.notifications => const NotificationsScreen(),
  ProfileRoutes.personalDetails => const PersonalDetailsScreen(),
  ProfileRoutes.editPersonalDetails => const PersonalDetailsEditScreen(),
  ProfileRoutes.about => const AboutScreen(),
  ProfileRoutes.experience => const ExperienceScreen(),
  ProfileRoutes.education => const EducationScreen(),
  ProfileRoutes.skills => const SkillsScreen(),
  ProfileRoutes.preferences => const PreferencesScreen(),
  ProfileRoutes.languages => const LanguagesScreen(),
  ProfileRoutes.socialLinks => const SocialLinksScreen(),
  ProfileRoutes.additionalInfo => const AdditionalInfoScreen(),
  ProfileRoutes.offline => const OfflineScreen(),
  _ => null,
};
