import 'job.dart';
import '../common/json_read.dart';

/// A learning post shown in "Upcoming events" (`learning_posts`).
class HomeEvent {
  const HomeEvent({
    required this.id,
    required this.title,
    required this.company,
    required this.image,
    required this.postedOn,
  });

  factory HomeEvent.fromJson(Map<String, dynamic> json) => HomeEvent(
    id: readInt(json, 'id'),
    title: readString(json, 'title'),
    company: readString(json, 'company_name'),
    image: readString(json, 'image'),
    postedOn: shortDate(readString(json, 'posted_on')),
  );

  final int id;
  final String title;
  final String company;
  final String image;
  final String postedOn;
}

/// `/professional_updated_home` payload (first element of `data`).
class HomeData {
  const HomeData({
    required this.userName,
    required this.profilePercentage,
    required this.isRecommended,
    required this.totalJobs,
    required this.totalProfessionals,
    required this.totalEmployers,
    required this.totalLearningPosts,
    required this.featuredJobs,
    required this.latestJobs,
    required this.events,
    this.isFirstVisit = false,
  });

  /// [isFirstVisit] is true when the API answered with error_code 200, which
  /// the web uses to start the guided tours for a new user.
  factory HomeData.fromJson(
    Map<String, dynamic> json, {
    bool isFirstVisit = false,
  }) => HomeData(
    userName: readString(json, 'user_name'),
    profilePercentage: readInt(json, 'profile_percentage'),
    isRecommended: json['is_recommended'] == true,
    totalJobs: readInt(json, 'total_jobs'),
    totalProfessionals: readInt(json, 'total_professionals'),
    totalEmployers: readInt(json, 'total_employers'),
    totalLearningPosts: readInt(json, 'total_learning_posts'),
    featuredJobs: readList(json['ai_job_details']).map(Job.fromJson).toList(),
    latestJobs: readList(json['applied_jobs']).map(Job.fromJson).toList(),
    events: readList(json['learning_posts']).map(HomeEvent.fromJson).toList(),
    isFirstVisit: isFirstVisit,
  );

  final String userName;
  final int profilePercentage;
  final bool isRecommended;
  final int totalJobs;
  final int totalProfessionals;
  final int totalEmployers;
  final int totalLearningPosts;
  final List<Job> featuredJobs;
  final List<Job> latestJobs;
  final List<HomeEvent> events;
  final bool isFirstVisit;
}
