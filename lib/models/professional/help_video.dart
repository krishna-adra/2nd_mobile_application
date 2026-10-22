final RegExp _embedSource = RegExp(r'''src=["']([^"']+)["']''');
final RegExp _videoId = RegExp(r'/embed/([A-Za-z0-9_-]+)');
const String _thumbnailTemplate =
    'https://img.youtube.com/vi/{id}/hqdefault.jpg';

/// A help video. The backend returns the YouTube embed iframe as `url`.
class HelpVideo {
  const HelpVideo({
    required this.id,
    required this.title,
    this.description = '',
    this.embedUrl = '',
    this.thumbnailUrl = '',
  });

  factory HelpVideo.fromJson(Map<String, dynamic> json) {
    final embed =
        _embedSource.firstMatch((json['url'] ?? '') as String)?.group(1) ?? '';
    final id = _videoId.firstMatch(embed)?.group(1);
    return HelpVideo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      embedUrl: embed,
      thumbnailUrl: id == null
          ? ''
          : _thumbnailTemplate.replaceFirst('{id}', id),
    );
  }

  final int id;
  final String title;
  final String description;

  /// The video's embed address, taken from the iframe the API sends.
  final String embedUrl;
  final String thumbnailUrl;
}
