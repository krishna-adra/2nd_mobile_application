import '../common/json_read.dart';

const String _ownerRole = 'OWNER';
const String _adminRole = 'employer_sub_admin';
const String _recruiterRole = 'recruiter';

/// A person a job post can be handed to (`recruiters` of a job card).
class HomeJobAssignee {
  const HomeJobAssignee({
    required this.userId,
    required this.name,
    required this.roleLabel,
  });

  factory HomeJobAssignee.fromJson(Map<String, dynamic> json) {
    final first = readString(json, 'first_name').trim();
    final rest = readString(json, 'full_name').trim();
    final last = rest.isEmpty ? readString(json, 'last_name').trim() : rest;
    return HomeJobAssignee(
      userId: readString(json, 'sub_user_id'),
      name: '$first $last'.trim(),
      roleLabel: switch (readString(json, 'role_name')) {
        _ownerRole => 'Owner',
        _adminRole => 'Admin',
        _recruiterRole => 'Recruiter',
        _ => '',
      },
    );
  }

  /// The backend's `sub_user_id`; sent as `user_id` when assigning.
  final String userId;
  final String name;

  /// "Owner", "Admin", "Recruiter", or empty when the backend sends no role.
  final String roleLabel;

  /// Up to two initials for the avatar.
  String get initials {
    final parts = name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    final letters = parts.length == 1
        ? parts.first[0]
        : '${parts.first[0]}${parts.last[0]}';
    return letters.toUpperCase();
  }
}
