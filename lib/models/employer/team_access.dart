import 'employer_org_profile.dart';

const String _kEmployerRole = 'employer';
const int _kFreeUsers = 0;
const int _kBasicUsers = 1;
const int _kPremiumUsers = 2;
const int _kPlatinumUsers = 5;

/// Who is looking at the hiring team: the signed-in user's backend role,
/// email (to spot their own row) and plan.
class TeamViewer {
  const TeamViewer({
    required this.userRole,
    required this.email,
    required this.pricingCategory,
  });

  /// `employer` (owner), `employer_sub_admin` or `recruiter`.
  final String userRole;
  final String email;
  final String pricingCategory;

  bool get isRecruiter => userRole.contains(kRecruiterRole);

  bool get isOwner => userRole == _kEmployerRole;

  bool isSelf(HiringMember member) =>
      email.isNotEmpty && member.email.toLowerCase() == email.toLowerCase();

  /// Web `EmployerDetailsCard.canEdit`: owners edit everyone, admins edit
  /// themselves and recruiters, recruiters edit only themselves.
  bool canEdit(HiringMember member) {
    if (isOwner) return true;
    if (userRole == kAdminRole) {
      return (member.roleName == kAdminRole && isSelf(member)) ||
          member.roleName == kRecruiterRole;
    }
    if (isRecruiter) return member.roleName == kRecruiterRole && isSelf(member);
    return false;
  }

  /// Web `EmployerDetailsCard.canDelete`: owners remove admins and
  /// recruiters, admins remove recruiters.
  bool canDelete(HiringMember member) {
    if (isOwner) {
      return member.roleName == kAdminRole || member.roleName == kRecruiterRole;
    }
    if (userRole == kAdminRole) return member.roleName == kRecruiterRole;
    return false;
  }

  /// Users the plan includes, or null when the plan has no limit rule.
  int? get userLimit {
    final plan = pricingCategory.toLowerCase();
    if (plan.contains('free')) return _kFreeUsers;
    if (plan.contains('basic')) return _kBasicUsers;
    if (plan.contains('premium')) return _kPremiumUsers;
    if (plan.contains('platinum')) return _kPlatinumUsers;
    return null;
  }

  /// Web `isEmployerDetailsDisabled`, inverted: recruiters never add users and
  /// the plan caps the team size.
  bool canAddUsers(int teamSize) {
    if (isRecruiter) return false;
    final limit = userLimit;
    return limit == null || teamSize < limit;
  }

  /// True when the Add users button is off because the plan is full (not
  /// because the viewer is a recruiter), so the upgrade note shows.
  bool isPlanFull(int teamSize) => !isRecruiter && !canAddUsers(teamSize);
}
