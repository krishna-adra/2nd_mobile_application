import '../common/html_text.dart';

const String _pdfExtension = '.pdf';

/// A downloadable guide or tool shown under Resources.
class LearningResource {
  const LearningResource({
    required this.id,
    required this.title,
    this.image = '',
    this.description = '',
    this.company = '',
    this.postedOn = '',
    this.viewCount = 0,
    this.attachedFile = '',
    this.url = '',
  });

  factory LearningResource.fromJson(Map<String, dynamic> json) =>
      LearningResource(
        id: (json['id'] as num?)?.toInt() ?? 0,
        title: (json['title'] ?? '') as String,
        image: (json['image'] ?? '') as String,
        description: htmlToPlainText(
          (json['detailed_description'] ?? '') as String,
        ),
        company: (json['company_name'] ?? '') as String,
        postedOn: (json['posted_on'] ?? '') as String,
        viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
        attachedFile: (json['attached_file'] ?? '') as String,
        url: (json['url'] ?? '') as String,
      );

  final int id;
  final String title;
  final String image;
  final String description;
  final String company;
  final String postedOn;
  final int viewCount;
  final String attachedFile;
  final String url;

  bool get hasPdf => attachedFile.toLowerCase().contains(_pdfExtension);

  /// The web hides resources whose title contains "test".
  bool get isTestEntry => title.toLowerCase().contains('test');
}
