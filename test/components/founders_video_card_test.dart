import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/app/professional/learn/video_player_screen.dart';
import 'package:second_careers/components/professional/home/founders_video_card.dart';
import 'package:second_careers/config/founders_media.dart';
import 'package:second_careers/stylesheet/app_theme.dart';

class _Recorder extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushed.add(route);
}

Future<_Recorder> _pump(WidgetTester tester, String base) async {
  final recorder = _Recorder();
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light, navigatorObservers: [recorder], home: Scaffold(body: FoundersVideoCard(base: base))),
  );
  return recorder;
}

void main() {
  test('video url is the CDN mp4 the web plays', () {
    expect(foundersVideoUrl(base: 'https://cdn.test/'), 'https://cdn.test/home_2nd_careers.mp4');
    expect(foundersVideoUrl(base: 'https://cdn.test'), 'https://cdn.test/home_2nd_careers.mp4');
    expect(foundersVideoUrl(base: ''), '');
  });

  testWidgets('tapping the poster opens the in-app player', (tester) async {
    final recorder = await _pump(tester, 'https://cdn.test/');
    await tester.tap(find.bySemanticsLabel('Play founders’ message video'));
    expect(recorder.pushed.length, 2, reason: 'home route plus the player');
    // The route is not built (no frame is pumped), so no video plugin is touched.
    final route = recorder.pushed.last as MaterialPageRoute<void>;
    final screen = route.builder(tester.element(find.byType(FoundersVideoCard))) as VideoPlayerScreen;
    expect(screen.url, 'https://cdn.test/home_2nd_careers.mp4');
  });

  testWidgets('without a CDN the tap shows a message and stays', (tester) async {
    final recorder = await _pump(tester, '');
    await tester.tap(find.bySemanticsLabel('Play founders’ message video'));
    await tester.pump();
    expect(recorder.pushed.length, 1);
    expect(find.text('The founders’ video is not available right now.'), findsOneWidget);
  });
}
