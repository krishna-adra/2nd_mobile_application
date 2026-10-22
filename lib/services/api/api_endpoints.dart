/// Every backend path in one place, mirroring the routes called from the web
/// app's `services/` folder. Services import these, never raw strings.
abstract final class ApiEndpoints {
  // Auth
  static const login = '/login';
  static const forgotPassword = '/forgot_password';
  static const updatePassword = '/update_password';
  static const resendEmail = '/resend_email';
  static const renewAccessToken = '/renewal_access_token';
  static const professionalRegister = '/professional_register';
  static const aboutYouData = '/about_you_data';
  static const yourCareerStoryData = '/your_career_story_data';
  static const professionalResumeBuilder = '/professional_resume_builder';

  // Home and profile
  static const userDashboardDetails = '/user_dashboard_details';
  static const professionalUpdatedHome = '/professional_updated_home';
  static const professionalProfileDashboard = '/professional_profile_dashboard';
  static const professionalProfileUpdate = '/professional_profile_update';
  static const professionalAboutUpdate = '/professional_about_update';
  static const professionalExperienceUpdate = '/professional_experience_update';
  static const professionalExperienceDelete = '/professional_experience_delete';
  static const professionalEducationUpdate = '/professional_education_update';
  static const professionalEducationDelete = '/professional_education_delete';
  static const professionalSkillsUpdate = '/professional_skills_update';
  static const professionalSkillDelete = '/professional_skill_delete';
  static const professionalLanguageUpdate = '/professional_language_update';
  static const professionalLanguageDelete = '/professional_language_delete';
  static const professionalPreferencesUpdate =
      '/professional_preferences_update';
  static const uploadUserProfilePic = '/upload_user_profile_pic';
  static const deleteUserProfilePic = '/delete_user_profile_pic';
  static const professionalProfileExtraction =
      '/professional_profile_extraction';
  static const deleteUserResume = '/delete_user_resume';
  static const professionalSocialLinkUpdate =
      '/professional_socail_link_update';
  static const professionalSocialLinkDelete =
      '/professional_social_link_delete';
  static const updateProfessionalAdditionalInfo =
      '/update_professional_additional_info';
  static const deleteProfessionalAdditionalInfo =
      '/delete_professional_additional_info';

  // Jobs
  static const professionalJobRecommendations =
      '/professional_job_recommendations';
  static const professionalRecommended = '/professional_recommended';
  static const professionalAppliedJobs = '/professional_applied_jobs';
  static const professionalSavedJobs = '/professional_saved_jobs';
  static const professionalJobSave = '/professional_job_save';
  static const unsaveJob = '/unsave_job';
  static const professionalJobApply = '/professional_job_apply';
  static const selectedJobDetails = '/selected_job_details';
  static const recommendationFeedback = '/professional_recommendation_feedback';
  static const professionalDashboard = '/professional_dashboard';
  static const jobsSearch = '/admin_jobs_meilisearch';
  static const searchResultApplied = '/search_result_applied';
  static const searchResultSaved = '/search_result_saved';
  static const recommendedJobHint = '/get_recommended_job_hint';
  static const publicJobLink = '/admin_get_public_job_link';

  // Learning
  static const professionalLearning = '/professional_learning';
  static const professionalEvents = '/professional_events';
  static const getTrainingData = '/get_training_data';
  static const professionalPerspectives = '/professional_get_perspectives';
  static const registerForListing = '/register_for_listing';
  static const learningPaymentSession = '/learning_payment_session';
  static const getMarketplace = '/get_marketplace';
  static const getListingView = '/get_listing_view';
  static const storeChatAnswers = '/store_chat_answers';
  static const chatbotEventsOpened = '/chatbot_events_opened';

  // Subscription plans
  static const getCheckoutStatus = '/get_checkout_status';
  static const createCheckoutSession = '/create_new_checkout_session';
  static const cancelSubscription = '/new_cancel_subscription';

  // Agents (Job Scout)
  static const jobScoutChat = '/job_scout_chat';
  static const jobScoutResults = '/get_job_scout_results';
  static const jobScoutSavedJobs = '/get_job_scout_saved_jobs';
  static const jobScoutSaveJob = '/job_scout_save_job';
  static const jobScoutJobFeedback = '/job_scout_job_feedback';
  static const jobRecommendationUsage =
      '/professional_job_recommendation_usage';
  static const agentsTabLog = '/2c_agents_tab_log';
  static const jobScoutDownloadLogs = '/job_scout_download_logs';
  static const chatBotWidget = '/chat_bot_widget';

  // Notifications, community, help
  static const professionalNotifications = '/professional_notifications';
  static const deleteNotifications = '/delete_notifications';
  static const professionalCommunity = '/professional_community';
  static const helpVideosDetails = '/get_help_videos_details';
}
