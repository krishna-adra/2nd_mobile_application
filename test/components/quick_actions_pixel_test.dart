import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/professional/home/quick_action_tiles.dart';
import 'package:second_careers/components/professional/home/quick_actions.dart';

const _sizes = [Size(390, 844), Size(360, 800), Size(412, 915), Size(320, 640)];
const _fonts = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];
const _gutter = 20.0;
const _outDir = String.fromEnvironment('PNG_DIR');

Future<void> _loadManrope() async {
  final loader = FontLoader('Manrope');
  for (final name in _fonts) {
    final bytes = File('assets/fonts/Manrope/Manrope-$name.ttf')
        .readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Manrope'),
      home: Scaffold(
        body: RepaintBoundary(
          key: const ValueKey('shot'),
          child: ColoredBox(
            color: const Color(0xFFF4F6FA),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(_gutter),
              child: QuickActions(
                openRoles: 12,
                onJobs: () {},
                onLearn: () {},
                onCommunity: () {},
                onAgents: () {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _save(WidgetTester tester, Size size) async {
  if (_outDir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('shot')),
    );
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/home-${size.width.toInt()}x${size.height.toInt()}.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Rect _tile(WidgetTester tester, String title) => tester.getRect(
  find.ancestor(of: find.text(title), matching: find.byType(SmallTile)),
);

void main() {
  setUpAll(_loadManrope);
  for (final size in _sizes) {
    testWidgets(
      'right column tiles are equal width and half the row at ${size.width.toInt()}dp',
      (tester) async {
        await _pump(tester, size);
        await _save(tester, size);
        final learning = _tile(tester, 'Learning');
        final community = _tile(tester, 'Community');
        final jobs = tester.getRect(find.byType(JobsTile));
        expect(community.width, learning.width);
        expect(community.left, learning.left);
        expect(community.width, jobs.width);
        expect(community.bottom, closeTo(jobs.bottom, 0.5));
        expect(learning.top, closeTo(jobs.top, 0.5));
      },
    );
  }
}
