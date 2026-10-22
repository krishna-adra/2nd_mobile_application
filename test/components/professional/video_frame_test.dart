import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/learn/video_controls_bar.dart';
import 'package:second_careers/components/professional/learn/video_frame.dart';
import 'package:second_careers/stylesheet/app_theme.dart';
import 'package:video_player/video_player.dart';

const _outDir = String.fromEnvironment('PLAYER_OUT');
const _duration = Duration(minutes: 2, seconds: 30);

/// A controller that never touches the platform: play/pause only flip the value.
class _FakeController extends VideoPlayerController {
  _FakeController() : super.networkUrl(Uri.parse('https://cdn.test/home.mp4')) {
    value = const VideoPlayerValue(
      duration: _duration,
      size: Size(1080, 1920),
      isInitialized: true,
    );
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);

  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);

  @override
  Future<void> seekTo(Duration position) async =>
      value = value.copyWith(position: position);

  @override
  // ignore: must_call_super
  Future<void> dispose() async {}
}

Widget _screen(VideoPlayerController c, GlobalKey key) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(
    appBar: AppBar(title: const Text('Founders message')),
    body: RepaintBoundary(
      key: key,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: VideoFrame(controller: c, onToggleFullscreen: () {}),
          ),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Founders message'),
            ),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'control bar hugs the bottom of a 16:9 frame at the top of the page',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = _FakeController();
      final key = GlobalKey();
      await tester.pumpWidget(_screen(controller, key));

      final frame = tester.getRect(find.byType(VideoFrame));
      final bar = tester.getRect(find.byType(VideoControlsBar));
      final appBarBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
      expect(frame.width, 390);
      expect(frame.height, closeTo(390 * 9 / 16, 0.5));
      expect(
        frame.top,
        closeTo(appBarBottom, 0.5),
        reason: 'frame sits under the app bar, not centred',
      );
      expect(bar.bottom, closeTo(frame.bottom, 0.5));
      expect(bar.left, frame.left);
      expect(bar.right, frame.right);
      expect(
        find.bySemanticsLabel('Play video'),
        findsOneWidget,
        reason: 'badge before the first play',
      );

      if (_outDir.isNotEmpty) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await boundary.toImage();
          final data = await img.toByteData(format: ui.ImageByteFormat.png);
          await Directory(_outDir).create(recursive: true);
          await File('$_outDir/player-portrait.png')
              .writeAsBytes(data!.buffer.asUint8List());
        });
      }
    },
  );

  testWidgets('controls hide 3s after playing starts and come back on tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = _FakeController();
    await tester.pumpWidget(_screen(controller, GlobalKey()));
    double opacity() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    await controller.play();
    await tester.pump();
    expect(opacity(), 1);
    await tester.pump(const Duration(seconds: 3, milliseconds: 100));
    expect(opacity(), 0);

    await tester.tapAt(const Offset(195, 150));
    await tester.pump();
    expect(opacity(), 1);
    await tester.tapAt(const Offset(195, 150));
    await tester.pump();
    expect(opacity(), 0);

    await controller.pause();
    await tester.pump();
    expect(opacity(), 1, reason: 'paused video keeps the controls');
    await tester.pump(const Duration(seconds: 4));
    expect(opacity(), 1);
  });
}
