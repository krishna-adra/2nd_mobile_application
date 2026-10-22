import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/professional/learn/video_player_screen.dart';
import 'package:second_careers/components/employer/applicants/document_viewer_screen.dart';
import 'package:second_careers/components/professional/learn/event_media_section.dart';
import 'package:second_careers/components/professional/learn/event_media_viewer.dart';
import 'package:second_careers/models/professional/event_detail.dart';
import 'package:second_careers/models/professional/event_media.dart';

const String _cdn = 'https://cdn.example.com/';

EventMedia _parse(dynamic media) => EventMedia.fromJson(media, cdnBase: _cdn);

Future<void> _pump(
  WidgetTester tester,
  EventMedia media,
  ValueChanged<EventMediaItem> onOpen,
) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: EventMediaSection(media: media, onOpen: onOpen),
      ),
    ),
  );
}

void main() {
  test('parses images, videos and attachments in web order', () {
    final media = _parse({
      'attachments': ['docs/guide.pdf'],
      'videos': ['v/intro.mp4'],
      'images': ['i/a.jpg', 'i/b.png'],
    });
    expect(media.items.map((i) => i.kind), [
      EventMediaKind.image,
      EventMediaKind.image,
      EventMediaKind.video,
      EventMediaKind.document,
    ]);
    expect(media.items.first.url, 'https://cdn.example.com/i/a.jpg');
    expect(media.items.last.name, 'guide.pdf');
  });

  test('tolerates missing, malformed and folder values', () {
    expect(_parse(null).items, isEmpty);
    expect(_parse({'images': 'x', 'videos': null}).items, isEmpty);
    final media = _parse({
      'images': ['', 'folder/', 5, null, 'i/ok.jpg'],
    });
    expect(media.items.length, 1);
  });

  test('visible only with images or videos, not attachments alone', () {
    expect(
      _parse({
        'attachments': ['d/a.pdf'],
      }).isVisible,
      isFalse,
    );
    expect(
      _parse({
        'videos': ['v/a.mp4'],
      }).isVisible,
      isTrue,
    );
    expect(_parse({}).isVisible, isFalse);
  });

  test('EventDetail carries the media block', () {
    final detail = EventDetail.fromJson({
      'title': 'T',
      'media': {'cover_image': 'c.jpg'},
    });
    expect(detail.media.isVisible, isFalse);
  });

  testWidgets('hidden when there is nothing to show', (tester) async {
    await _pump(tester, const EventMedia(), (_) {});
    expect(find.text('Media Library'), findsNothing);
  });

  testWidgets('shows header and tiles; taps report the item', (tester) async {
    final media = _parse({
      'images': ['i/a.jpg'],
      'videos': ['v/a.mp4'],
      'attachments': ['d/guide.pdf'],
    });
    final opened = <EventMediaItem>[];
    await _pump(tester, media, opened.add);
    expect(find.text('Media Library'), findsOneWidget);
    expect(
      find.text('Browse related videos and images for this listing.'),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('View video 1 of 1'));
    await tester.tap(find.bySemanticsLabel('Open guide.pdf'));
    expect(opened.map((i) => i.kind), [
      EventMediaKind.video,
      EventMediaKind.document,
    ]);
  });

  test('viewer routing: video player, document viewer otherwise', () {
    final media = _parse({
      'images': ['i/a.jpg'],
      'videos': ['v/a.mp4'],
      'attachments': ['d/guide.pdf'],
    });
    final viewers = media.items.map(buildEventMediaViewer).toList();
    expect(viewers[0], isA<DocumentViewerScreen>());
    expect(viewers[1], isA<VideoPlayerScreen>());
    expect(viewers[2], isA<DocumentViewerScreen>());
  });
}
