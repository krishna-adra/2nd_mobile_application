import 'api_endpoints.dart';

/// Every backend path the employer side calls, mirroring the web's
/// `services/employer/index.js` plus the employer parts of `services/auth`
/// and the pages under `app/(routes)/employer`. Shared endpoints point at
/// [ApiEndpoints] so the path lives in one place. Services import these, never
/// raw strings. All calls send `x-role: employer` (see `ApiClient.role`).
abstract final class EmployerEndpoints {
  // Auth and session (shared endpoints; the employer signs in through `/login`)
  static const login = ApiEndpoints.login;
  static const forgotPassword = ApiEndpoints.forgotPassword;
  static const updatePassword = ApiEndpoints.updatePassword;
  static const resendEmail = ApiEndpoints.resendEmail;
  static const renewAccessToken = ApiEndpoints.renewAccessToken;
  static const userDashboardDetails = ApiEndpoints.userDashboardDetails;
  static const chatBotWidget = ApiEndpoints.chatBotWidget;

  // Signup: body `flag` is `new_user_signup` (step 1) or `employer_account_details` (step 2)
  static const employerRegister = '/employer_register';

  // Home: job posts
  static const homeDashboard = '/get_new_home_dashboard';
  static const updateJobStatus = '/update_status_job_post';
  static const appliedClosedJobCandidates = '/get_applied_close_job';
  static const closeJob = '/close_job';
  static const assignJob = '/assign_jobs';
  static const deleteJobPost = '/delete_job_post';
  static const getJobPost = '/get_job_post';

  /// GET; the saved draft of an unfinished job post.
  static const jobPostDraft = '/job_post_draft_get';
  static const saveJobDraft = '/draft_job_post';

  // Post a job
  static const createJobPost = '/employer_job_post';
  static const editJobPost = '/edit_employer_job_post';

  // Applicants
  /// The web passes this as the endpoint for the applicants list.
  static const applicantsDashboard = '/candidates_dashboard_view';

  /// Same list, opened from an email link (body `from_notification: true`).
  static const applicantsFromMail = '/applicants_view_mail';
  static const filterApplicantsByRole = '/filter_professionals';
  static const filterApplicantsByStatus = '/filter_by_application_status';
  static const invitedApplicants = '/invited_applicants_view';
  static const searchInvitedApplicants = '/invited_applicants_search';
  static const bestFitApplicants = '/best_fit_applicants';
  static const bestFitFeedback = '/employer_best_fit_feedback';
  static const applicantDetail = '/get_selected_professional_detail';
  static const saveApplicantNotes = '/update_custom_notes';
  static const updateApplicationStatus = '/update_application_status';

  /// Multipart form (invite to interview with attachments).
  static const inviteToInterview = '/update_interview_status';

  // Pool
  static const poolDashboard = '/pool_dashboard_view';
  static const poolSearchFilter = '/pool_dashboard_search_filter';

  /// Full profile of one professional, from the pool or an applicant card.
  static const poolCandidateDetail = '/on_click_load_more';

  /// Jobs the employer can invite a professional to apply for.
  static const employerJobs = '/fetch_employer_jobs';
  static const inviteToApply = '/invite_by_employer';

  /// Shareable public link of a professional's profile.
  static const publicProfileLink = '/admin_display_professional_details';

  // Profile and team
  /// GET.
  static const profileDashboard = '/employer_profile_dashboard';
  static const uploadLogo = ApiEndpoints.uploadUserProfilePic;
  static const deleteLogo = ApiEndpoints.deleteUserProfilePic;
  static const updateCompanyDetails = '/update_company_details';
  static const updateOrganisationDescription = '/update_org_description';
  static const addTeamMember = '/add_team_members';
  static const updateTeamMember = '/update_team_members';

  /// Used instead of [updateTeamMember] when the edited user is the owner.
  static const updateHiringTeamDetails = '/update_hiring_team_details';
  static const deleteTeamMember = '/delete_team_members';

  // Plans and payment
  static const checkoutStatus = ApiEndpoints.getCheckoutStatus;
  static const createCheckoutSession = ApiEndpoints.createCheckoutSession;

  /// GET; starts the Free plan (India only).
  static const createFreeSession = '/create_free_session';

  /// GET; billing details of the signed-in employer.
  static const checkoutUser = '/get_checkout_user';

  /// Reports the payment result after checkout.
  static const updateCheckoutStatus = '/update_checkout_status';

  /// GET for non-Indian users, POST with `email_id` for Indian users.
  static const cancelSubscription = ApiEndpoints.cancelSubscription;

  // Notifications and help (the web shares these across roles)
  static const notifications = ApiEndpoints.professionalNotifications;
  static const deleteNotifications = ApiEndpoints.deleteNotifications;
  static const helpVideos = ApiEndpoints.helpVideosDetails;
}
