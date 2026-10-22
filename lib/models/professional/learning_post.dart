/// An on-demand recording or a perspective article. Both share the community
/// post shape; as on the web, `share_url` is both the recording's video
/// address and the article's link (`join_url` is not played anywhere).
class LearningPost {
  const LearningPost({
    required this.id,
    required this.title,
    this.image = '',
    this.summary = '',
    this.videoUrl = '',
    this.articleUrl = '',
    this.category = '',
  });

  factory LearningPost.fromJson(Map<String, dynamic> json) => LearningPost(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: (json['title'] ?? '') as String,
    image: (json['image'] ?? '') as String,
    summary: (json['short_description'] ?? '') as String,
    videoUrl: (json['share_url'] ?? '') as String,
    articleUrl: (json['share_url'] ?? '') as String,
    category: (json['type_of_community'] ?? '') as String,
  );

  final int id;
  final String title;
  final String image;
  final String summary;
  final String videoUrl;
  final String articleUrl;

  /// `type_of_community`, used as the category chip on the on-demand page.
  final String category;
}
