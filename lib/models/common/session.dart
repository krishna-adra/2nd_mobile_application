import '../employer/employer_plan.dart';
import 'user_role.dart';

/// What `/login` returns that the app needs to keep (web: `access_log` and
/// `project_log` cookies).
class Session {
  const Session({
    required this.email,
    required this.role,
    required this.registrationStatus,
    this.paymentStatus = '',
    this.pricingCategory = '',
    this.showProfileOverlay = false,
    this.isRecruiter = false,
  });

  final String email;
  final String role;

  /// Last completed signup step, or empty when signup is finished.
  final String registrationStatus;
  final String paymentStatus;
  final String pricingCategory;
  final bool showProfileOverlay;

  /// True for the employer sub-role that cannot manage plans.
  final bool isRecruiter;

  bool get isProfessional => role == 'professional';

  UserRole get userRole => UserRole.fromBackend(role);

  bool get isEmployer => userRole == UserRole.employer;

  /// Employers whose plan is missing or lapsed land on pricing after login.
  bool get needsEmployerUpgrade =>
      isEmployer &&
      employerNeedsUpgrade(
        paymentStatus: paymentStatus,
        pricingCategory: pricingCategory,
      );
}
