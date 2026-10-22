import '../../validate/common/validators.dart';
import '../../validate/employer/employer_profile_validators.dart';
import 'employer_org_profile.dart';

/// What the add / edit user form holds, with the web's validation and the body
/// of `/add_team_members`, `/update_team_members` and `/update_hiring_team_details`.
class TeamMemberForm {
  const TeamMemberForm({
    this.userId,
    this.firstName = '',
    this.lastName = '',
    this.designation = '',
    this.countryCode = '',
    this.phone = '',
    this.email = '',
    this.access = '',
  });

  factory TeamMemberForm.fromMember(HiringMember member) => TeamMemberForm(
    userId: member.userId,
    firstName: member.firstName,
    lastName: member.lastName,
    designation: member.designation,
    countryCode: member.countryCode,
    phone: member.phoneNumber,
    email: member.email,
    access: member.roleName,
  );

  /// Set when editing.
  final String? userId;
  final String firstName;
  final String lastName;
  final String designation;

  /// Dial code without the plus sign.
  final String countryCode;
  final String phone;
  final String email;

  /// Backend role: `employer_sub_admin`, `recruiter` or `OWNER`.
  final String access;

  bool get isEdit => userId != null;

  bool get isOwner => access == kOwnerRole;

  /// Web phone input: leading zeros are dropped from the national number.
  String get nationalNumber => phone.trim().replaceFirst(RegExp(r'^0+'), '');

  FormErrors validate() => validateTeamMember(
    accessType: access,
    countryCode: countryCode,
    email: email.trim(),
    firstName: firstName.trim(),
    lastName: lastName.trim(),
    contactNumber: nationalNumber,
    designation: designation.trim(),
  );

  Map<String, dynamic> toPayload() => {
    'access_type': access,
    'country_code': countryCode,
    'email_id': email.trim(),
    'first_name': firstName.trim(),
    'last_name': lastName.trim(),
    'contact_number': nationalNumber,
    'designation': designation.trim(),
    if (userId != null) 'user_id': int.tryParse(userId!) ?? userId,
    if (userId != null) 'sub_user_id': int.tryParse(userId!) ?? userId,
  };
}
