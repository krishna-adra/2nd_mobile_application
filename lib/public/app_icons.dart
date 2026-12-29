import 'package:flutter/material.dart';

/// Every icon the app uses: Flutter's Material rounded set, named by purpose
/// (the Flutter equivalent of `public/icons.js`). Screens write
/// `AppIcons.jobs`, never a raw `Icons.xxx`.
abstract final class AppIcons {
  // Navigation
  static const home = Icons.home_rounded;
  static const jobs = Icons.work_rounded;
  static const learn = Icons.school_rounded;
  static const agents = Icons.smart_toy_rounded;
  static const profile = Icons.person_rounded;
  static const notifications = Icons.notifications_rounded;
  static const menu = Icons.menu_rounded;
  static const back = Icons.arrow_back_rounded;
  static const forward = Icons.arrow_forward_rounded;
  static const close = Icons.close_rounded;
  static const chevronRight = Icons.chevron_right_rounded;
  static const chevronDown = Icons.keyboard_arrow_down_rounded;
  static const check = Icons.check_rounded;
  static const checkCircle = Icons.check_circle_rounded;
  static const radioOff = Icons.radio_button_unchecked_rounded;
  static const radioOn = Icons.radio_button_checked_rounded;
  static const mailSent = Icons.mark_email_read_rounded;
  static const lockReset = Icons.lock_reset_rounded;
  static const roleProfessional = Icons.work_history_rounded;
  static const roleEmployer = Icons.apartment_rounded;
  static const rolePartner = Icons.handshake_rounded;
  static const add = Icons.add_rounded;
  static const more = Icons.more_horiz_rounded;

  // Actions
  static const search = Icons.search_rounded;
  static const filter = Icons.tune_rounded;
  static const sort = Icons.swap_vert_rounded;
  static const bookmark = Icons.bookmark_rounded;
  static const bookmarkOutline = Icons.bookmark_border_rounded;
  static const share = Icons.share_rounded;
  static const send = Icons.send_rounded;
  static const edit = Icons.edit_rounded;
  static const delete = Icons.delete_outline_rounded;
  static const download = Icons.download_rounded;
  static const upload = Icons.upload_file_rounded;
  static const camera = Icons.photo_camera_rounded;
  static const logout = Icons.logout_rounded;

  // Fields
  static const mail = Icons.mail_rounded;
  static const lock = Icons.lock_rounded;
  static const visibility = Icons.visibility_rounded;
  static const visibilityOff = Icons.visibility_off_rounded;
  static const phone = Icons.call_rounded;
  static const person = Icons.person_rounded;
  static const city = Icons.location_city_rounded;

  // Job and learning meta
  static const location = Icons.location_on_rounded;
  static const schedule = Icons.schedule_rounded;
  static const payments = Icons.payments_rounded;
  static const event = Icons.event_rounded;
  static const verified = Icons.verified_rounded;
  static const groups = Icons.groups_rounded;
  static const pdf = Icons.picture_as_pdf_rounded;
  static const play = Icons.play_circle_rounded;
  static const company = Icons.apartment_rounded;
  static const globe = Icons.public_rounded;
  static const star = Icons.star_rounded;
  static const timer = Icons.timer_rounded;
  static const category = Icons.category_rounded;
  static const info = Icons.info_outline_rounded;
  static const help = Icons.help_outline_rounded;
  static const community = Icons.forum_rounded;
  static const support = Icons.support_agent_rounded;
  static const wifiOff = Icons.wifi_off_rounded;
  static const refresh = Icons.refresh_rounded;
  static const workspace = Icons.workspace_premium_rounded;
  static const school = Icons.school_rounded;
  static const language = Icons.translate_rounded;
  static const link = Icons.link_rounded;
  static const video = Icons.videocam_rounded;
  static const lightbulb = Icons.lightbulb_rounded;

  // Jobs
  static const searchOff = Icons.search_off_rounded;
  static const bookmarkAdd = Icons.bookmark_add_rounded;
  static const favorite = Icons.favorite_rounded;
  static const autoAwesome = Icons.auto_awesome_rounded;
  static const expandMore = Icons.expand_more_rounded;
  static const copy = Icons.content_copy_rounded;
  static const psychology = Icons.psychology_rounded;

  // Agents and Navi
  static const history = Icons.history_rounded;
  static const travelExplore = Icons.travel_explore_rounded;
  static const chat = Icons.chat_bubble_outline_rounded;
  static const hourglass = Icons.hourglass_bottom_rounded;
  static const clearSearch = Icons.delete_sweep_rounded;
  static const thumbUp = Icons.thumb_up_alt_rounded;
  static const thumbDown = Icons.thumb_down_alt_rounded;
  static const moreVertical = Icons.more_vert_rounded;

  // Learn, community and pricing
  static const playArrow = Icons.play_arrow_rounded;
  static const pause = Icons.pause_rounded;
  static const replay = Icons.replay_rounded;
  static const fullscreenExit = Icons.fullscreen_exit_rounded;
  static const menuBook = Icons.menu_book_rounded;
  static const article = Icons.article_rounded;
  static const eventSeat = Icons.event_seat_rounded;
  static const calendarMonth = Icons.calendar_month_rounded;
  static const trendingUp = Icons.trending_up_rounded;
  static const openInNew = Icons.open_in_new_rounded;
  static const chevronLeft = Icons.chevron_left_rounded;
  static const sensors = Icons.sensors_rounded;

  // Home, notifications and profile
  static const campaign = Icons.campaign_rounded;
  static const notificationsOff = Icons.notifications_off_rounded;
  static const badge = Icons.badge_rounded;
  static const preferences = Icons.tune_rounded;
  static const workHistory = Icons.work_history_rounded;
  static const homeWork = Icons.home_work_rounded;
  static const flightTakeoff = Icons.flight_takeoff_rounded;
  static const settings = Icons.settings_rounded;
  static const clearAll = Icons.done_all_rounded;

  // Bottom navigation: outlined forms for inactive tabs
  static const jobsOutline = Icons.work_outline_rounded;
  static const learnOutline = Icons.school_outlined;
  static const agentsOutline = Icons.smart_toy_outlined;
  static const profileOutline = Icons.person_outline_rounded;
  static const personSearch = Icons.person_search_rounded;
  static const personSearchOutline = Icons.person_search_outlined;
  static const groupsOutline = Icons.groups_outlined;
  static const companyOutline = Icons.apartment_outlined;
  static const description = Icons.description_rounded;
  static const gallery = Icons.photo_library_rounded;
  static const diamond = Icons.diamond_rounded;
  static const infoFilled = Icons.info_rounded;
  static const rocketLaunch = Icons.rocket_launch_rounded;
  static const coPresent = Icons.co_present_rounded;
  static const diversity = Icons.diversity_3_rounded;
  static const trackChanges = Icons.track_changes_rounded;
  static const volumeUp = Icons.volume_up_rounded;
  static const fullscreen = Icons.fullscreen_rounded;

  // Employer pricing and checkout
  static const bolt = Icons.bolt_rounded;
  static const celebration = Icons.celebration_rounded;
  static const gift = Icons.card_giftcard_rounded;
  static const remove = Icons.remove_rounded;

  // Employer post-a-job wizard
  static const postNewJob = Icons.edit_square;
  static const postDraft = Icons.edit_note_rounded;
  static const postCloudSync = Icons.cloud_sync_rounded;
  static const postCloudDone = Icons.cloud_done_rounded;
  static const postSyncing = Icons.sync_rounded;
  static const postError = Icons.error_rounded;
  static const postNotifyActive = Icons.notifications_active_rounded;
  static const postManager = Icons.manage_accounts_rounded;
  static const postVerifiedUser = Icons.verified_user_rounded;
  static const postRepeat = Icons.event_repeat_rounded;
  static const postHeading = Icons.title_rounded;
  static const postBold = Icons.format_bold_rounded;
  static const postItalic = Icons.format_italic_rounded;
  static const postUnderline = Icons.format_underlined_rounded;
  static const postBulleted = Icons.format_list_bulleted_rounded;
  static const postNumbered = Icons.format_list_numbered_rounded;

  // Employer home and notifications
  static const manageSearch = Icons.manage_search_rounded;
  static const allInclusive = Icons.all_inclusive_rounded;
  static const pendingActions = Icons.pending_actions_rounded;
  static const howToReg = Icons.how_to_reg_rounded;
  static const manageAccounts = Icons.manage_accounts_rounded;
  static const personAdd = Icons.person_add_alt_rounded;
  static const swipeLeft = Icons.swipe_left_rounded;
  static const timelapse = Icons.timelapse_rounded;
  static const militaryTech = Icons.military_tech_rounded;
  static const paid = Icons.paid_rounded;

  // Employer applicants
  static const unfoldMore = Icons.unfold_more_rounded;
  static const eventAvailable = Icons.event_available_rounded;
  static const cancelCircle = Icons.cancel_rounded;
  static const errorOutline = Icons.error_outline_rounded;
  static const notes = Icons.edit_note_rounded;

  // Employer pool and profile
  static const iosShare = Icons.ios_share_rounded;
  static const laptop = Icons.laptop_mac_rounded;
  static const businessCenter = Icons.business_center_rounded;
  static const corporateFare = Icons.corporate_fare_rounded;
  static const domain = Icons.domain_rounded;
  static const verifiedUser = Icons.verified_user_rounded;
  static const personRemove = Icons.person_remove_rounded;
  static const folderOpen = Icons.folder_open_rounded;
  static const mailOutline = Icons.mail_outline_rounded;
  static const visibilityOutline = Icons.visibility_outlined;
}
