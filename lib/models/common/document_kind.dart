const Set<String> _kImageTypes = {'png', 'jpg', 'jpeg', 'webp', 'gif'};

/// How the in-app document viewer shows a file.
enum DocumentKind {
  pdf,
  image,

  /// Word files and anything else: opened outside the app.
  other;

  /// The kind of the file at [url], judged by its extension (query ignored).
  static DocumentKind of(String url) {
    final path = Uri.tryParse(url.trim())?.path ?? url;
    final dot = path.lastIndexOf('.');
    final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
    if (extension == 'pdf') return pdf;
    return _kImageTypes.contains(extension) ? image : other;
  }
}
