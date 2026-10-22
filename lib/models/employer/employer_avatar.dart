import '../../store/common/user_store.dart';
import 'employer_org_profile.dart';

/// The one CDN path every employer avatar shows (navbar, side menu, profile
/// logo tile): the user's own photo, else the organisation logo, else the
/// shared default picture, all with the same cache-busting version.
String employerAvatarPath(UserStore store, EmployerOrgProfile? org) =>
    store.avatarPath(fallback: org != null && org.hasLogo ? org.logo : '');
