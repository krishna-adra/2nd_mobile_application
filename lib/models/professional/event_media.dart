import '../../config/cdn_url.dart';

/// What a Media Library tile opens.
enum EventMediaKind { image, video, document }

/// One Media Library entry: [url] is the resolved CDN address, [name] the
/// file name shown on document tiles and used in labels.
class EventMediaItem {
  const EventMediaItem({
    required this.kind,
    required this.url,
    required this.name,
  });

  final EventMediaKind kind;
  final String url;
  final String name;
}

/// The `media` block of `/get_listing_view` (web: `images`, `videos` and
/// `attachments` are lists of CDN-relative paths). Missing lists, non-text
/// entries, empty values and folder paths are skipped.
class EventMedia {
  const EventMedia({this.items = const []});

  /// Tolerant parse; [cdnBase] overrides the configured CDN (tests).
  factory EventMedia.fromJson(dynamic media, {String? cdnBase}) {
    if (media is! Map) return const EventMedia();
    final items = <EventMediaItem>[
      ..._read(media['images'], EventMediaKind.image, cdnBase),
      ..._read(media['videos'], EventMediaKind.video, cdnBase),
      ..._read(media['attachments'], EventMediaKind.document, cdnBase),
    ];
    return EventMedia(items: items);
  }

  /// Images, then videos, then attachments (the web's carousel order).
  final List<EventMediaItem> items;

  /// Web: the section renders only when there are images or videos;
  /// attachments alone do not open it.
  bool get isVisible => items.any((i) => i.kind != EventMediaKind.document);

  static Iterable<EventMediaItem> _read(
    dynamic list,
    EventMediaKind kind,
    String? cdnBase,
  ) sync* {
    if (list is! List) return;
    for (final entry in list) {
      if (entry is! String) continue;
      final url = resolveCdnUrl(entry, base: cdnBase);
      if (url == null) continue;
      yield EventMediaItem(
        kind: kind,
        url: url,
        name: Uri.tryParse(url)?.pathSegments.lastOrNull ?? '',
      );
    }
  }
}
