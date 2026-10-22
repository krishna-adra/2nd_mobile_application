import 'avatar_source.dart';

/// Header data from `/user_dashboard_details`: who is signed in, how complete
/// the profile is, plan, and unread notifications.
class UserSummary {
  const UserSummary({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.profilePercentage,
    required this.notificationCount,
    this.profileImage = '',
    this.pricingCategory = '',
    this.paymentStatus = '',
    this.isUnlimitedJobs = false,
    this.userRole = '',
    this.companyName = '',
    this.remainingDays,
    this.country = '',
    this.isCancelled = false,
  });

  factory UserSummary.fromJson(Map<String, dynamic> data) {
    final details = (data['user_details'] as List? ?? const []);
    final user = details.isEmpty
        ? const <String, dynamic>{}
        : details.first as Map<String, dynamic>;
    return UserSummary(
      firstName: (user['first_name'] ?? '') as String,
      lastName: (user['last_name'] ?? '') as String,
      email: (user['email_id'] ?? '') as String,
      profilePercentage: (user['profile_percentage'] as num?)?.toInt() ?? 0,
      notificationCount: (data['notification_count'] as num?)?.toInt() ?? 0,
      profileImage: (user['profile_image'] ?? '') as String,
      pricingCategory: (user['pricing_category'] ?? '') as String,
      paymentStatus: (user['payment_status'] ?? '') as String,
      isUnlimitedJobs: user['is_unlimited_jobs'] == true,
      userRole: (user['user_role'] ?? '') as String,
      companyName: (user['company_name'] ?? '') as String,
      remainingDays: int.tryParse('${user['remaining_days'] ?? ''}'),
      country: (user['country'] ?? '').toString(),
      isCancelled: user['is_cancelled'] == 'Y',
    );
  }

  /// The same summary with a new unread-notification count.
  UserSummary withNotificationCount(int count) => UserSummary(
    firstName: firstName,
    lastName: lastName,
    email: email,
    profilePercentage: profilePercentage,
    notificationCount: count,
    profileImage: profileImage,
    pricingCategory: pricingCategory,
    paymentStatus: paymentStatus,
    isUnlimitedJobs: isUnlimitedJobs,
    userRole: userRole,
    companyName: companyName,
    remainingDays: remainingDays,
    country: country,
    isCancelled: isCancelled,
  );

  final String firstName;
  final String lastName;
  final String email;
  final int profilePercentage;
  final int notificationCount;
  final String profileImage;
  final String pricingCategory;
  final String paymentStatus;
  final bool isUnlimitedJobs;

  /// Backend role, e.g. `employer`, `recruiter` or `employer_sub_admin`.
  final String userRole;

  /// Employer organisation name; empty for professionals.
  final String companyName;

  /// Days left on the employer plan; null when the backend does not send it.
  final int? remainingDays;

  /// The professional's country; the default of the jobs country filter (web: `project_log.professional.country`).
  final String country;

  /// Whether the employer cancelled the subscription (it runs on until the period ends).
  final bool isCancelled;

  /// CDN path of the user's own photo, or '' when none was set or it is the
  /// default picture (`AvatarSource.resolve` then supplies the default image).
  String get photoPath {
    final path = profileImage.trim();
    return AvatarSource.isDefault(path) ? '' : path;
  }

  /// Recruiters cannot manage plans.
  bool get isRecruiter => userRole.contains('recruiter');

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final a = firstName.isEmpty ? '' : firstName[0];
    final b = lastName.isEmpty ? '' : lastName[0];
    final value = '$a$b'.toUpperCase();
    return value.isEmpty ? '2C' : value;
  }

  /// Web gates job apply on profile completeness.
  bool get isProfileComplete => profilePercentage >= 100;
}
